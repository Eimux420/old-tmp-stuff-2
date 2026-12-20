--!strict

-- Studs per side of a spatial grid bucket. Close to the widest spray spot, so
-- a spray reads only a few buckets.
const BUCKET_SIZE = 2

const DirtTypes = require("./DirtTypes")
type Cell = DirtTypes.Cell
type DirtKind = DirtTypes.DirtKind
type DirtSettings = DirtTypes.DirtSettings
type Spray = DirtTypes.Spray

local Module = {}
Module.__index = Module

export type DirtField = typeof(setmetatable(
	{} :: {
		Cells: { Cell },
		Settings: DirtSettings,
		Kinds: { DirtKind },
		Amounts: { number },
		Changes: { [number]: number },
		Buckets: { [Vector3]: { number }? },
		StartingTotal: number,
		RemainingTotal: number,
		IsWashed: boolean,
	},
	Module
))

local function getBucketKey(position: Vector3): Vector3
	return (position / BUCKET_SIZE):Floor()
end

--[[
	Holds how dirty each cell of one vehicle is, and cleans the cells a spray
	reaches. Cell ids are the indexes into cells. Call Dirty before anything
	else, since a new field holds no dirt.
]]
function Module.new(cells: { Cell }, settings: DirtSettings): DirtField
	local buckets = {}
	for cellId, cell in cells do
		local key = getBucketKey(cell.Position)
		local bucket = buckets[key]
		if bucket then
			table.insert(bucket, cellId)
		else
			buckets[key] = { cellId }
		end
	end

	local self = {
		Cells = cells,
		Settings = settings,
		Kinds = {},
		Amounts = {},
		Changes = {},
		Buckets = buckets,
		StartingTotal = 0,
		RemainingTotal = 0,
		IsWashed = false,
	}

	return setmetatable(self, Module)
end

--[[
	Covers every cell in fresh dirt with a new pattern. Mud gathers in noise
	patches that grow more likely toward the bottom of the vehicle.
]]
function Module.Dirty(self: DirtField, random: Random)
	local settings = self.Settings
	local pattern = settings.MudPattern

	local lowest, highest = math.huge, -math.huge
	for _, cell in self.Cells do
		lowest = math.min(lowest, cell.Position.Y)
		highest = math.max(highest, cell.Position.Y)
	end
	local height = math.max(highest - lowest, 1e-3)

	-- A random offset into the noise field gives each dirtying new patches.
	local noiseOffset = Vector3.new(
		random:NextNumber(0, 1000),
		random:NextNumber(0, 1000),
		random:NextNumber(0, 1000)
	)

	local total = 0
	for cellId, cell in self.Cells do
		local lowness = 1 - (cell.Position.Y - lowest) / height
		local noisePoint = cell.Position / pattern.PatchSize + noiseOffset
		-- math.noise stays roughly within -0.5 to 0.5, so this lands near 0
		-- to 1.
		local patchiness = math.noise(noisePoint.X, noisePoint.Y, noisePoint.Z) + 0.5
		local score = lowness * pattern.LowBias + patchiness * (1 - pattern.LowBias)

		local kind: DirtKind = if score > pattern.Threshold then "Mud" else "Dust"
		local kindSettings = if kind == "Mud" then settings.Mud else settings.Dust
		local amount = random:NextNumber(kindSettings.MinAmount, kindSettings.MaxAmount)

		self.Kinds[cellId] = kind
		self.Amounts[cellId] = amount
		total += amount
	end

	self.StartingTotal = total
	self.RemainingTotal = total
	self.IsWashed = false
	-- Changes from before would overwrite the new dirt once they're sent.
	self.Changes = {}
end

--[[
	Removes dirt from the cells inside the spray's spot for deltaTime seconds.
	Returns true only on the call that takes the vehicle past the WashedAt
	fraction, so a caller can react to each wash once.
]]
function Module.Clean(self: DirtField, spray: Spray, deltaTime: number): boolean
	local settings = self.Settings
	local radius = spray.Radius
	local reach = Vector3.one * radius
	local low = getBucketKey(spray.Center - reach)
	local high = getBucketKey(spray.Center + reach)

	for x = low.X, high.X do
		for y = low.Y, high.Y do
			for z = low.Z, high.Z do
				local bucket = self.Buckets[Vector3.new(x, y, z)]
				if not bucket then
					continue
				end

				for _, cellId in bucket do
					local amount = self.Amounts[cellId]
					if amount <= 0 then
						continue
					end

					local cell = self.Cells[cellId]
					local distance = (cell.Position - spray.Center).Magnitude
					if distance > radius then
						continue
					end

					-- The far side of a panel sits inside the spot's radius
					-- too, but the water can't reach it.
					if cell.Normal:Dot(spray.Origin - cell.Position) <= 0 then
						continue
					end

					local hardness = if self.Kinds[cellId] == "Mud"
						then settings.Mud.Hardness
						else settings.Dust.Hardness
					local edgeLoss = (1 - spray.EdgeStrength) * (distance / radius) ^ 2
					local removed = spray.Strength * (1 - edgeLoss) * deltaTime / hardness
					local newAmount = math.max(amount - removed, 0)

					self.Amounts[cellId] = newAmount
					self.Changes[cellId] = newAmount
					self.RemainingTotal -= amount - newAmount
				end
			end
		end
	end

	if self.IsWashed or self:GetCleanFraction() < settings.WashedAt then
		return false
	end

	self.IsWashed = true
	return true
end

--[[
	Returns the cells whose amount changed since the last call, mapped to their
	current amount, and starts a new empty set.
]]
function Module.TakeChanges(self: DirtField): { [number]: number }
	local changes = self.Changes
	self.Changes = {}
	return changes
end

function Module.GetAmount(self: DirtField, cellId: number): number
	return self.Amounts[cellId] or 0
end

--[[
	Returns the fraction of the starting dirt that has been removed, from 0
	to 1.
]]
function Module.GetCleanFraction(self: DirtField): number
	if self.StartingTotal <= 0 then
		return 1
	end

	return 1 - self.RemainingTotal / self.StartingTotal
end

return Module
