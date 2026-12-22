--!strict
--!native
--!optimize 2

const SeasonTestMap = require("../SeasonTestMap")

const VOXEL = 4
-- Cells along each side of the piece that is written at once
const CHUNK = 64
-- Terrain thinner than 64 studs can go missing on a device while it loads.
const BOTTOM = -88
-- Under this height all of the ground is the same.
const DEEP = -24
-- Terrain stands this much higher than what is written.
const RISE = VOXEL / 2

local Module = {}

type Channel = { { { number } } }

local function writeChunk(plan: SeasonTestMap.Plan, firstColumn: number, firstRow: number)
	local side = plan.Side
	local columns = math.min(CHUNK, side - firstColumn)
	local rows = math.min(CHUNK, side - firstRow)
	local highest = SeasonTestMap.Water
	for column = firstColumn, firstColumn + columns - 1 do
		for row = firstRow, firstRow + rows - 1 do
			local height = buffer.readf32(plan.Heights, 4 * (row * side + column)) - RISE
			highest = math.max(highest, height)
		end
	end
	local layers = math.ceil((highest - DEEP) / VOXEL)

	local solids: Channel = table.create(columns)
	local amounts: Channel = table.create(columns)
	local waters: Channel = table.create(columns)
	local heights: { number } = table.create(rows, 0)
	local slots: { number } = table.create(rows, 0)
	for column = 1, columns do
		for row = 1, rows do
			local cell = (firstRow + row - 1) * side + firstColumn + column - 1
			heights[row] = buffer.readf32(plan.Heights, 4 * cell) - RISE
			slots[row] = buffer.readu8(plan.Slots, cell)
		end
		local solidLayers: { { number } } = table.create(layers)
		local amountLayers: { { number } } = table.create(layers)
		local waterLayers: { { number } } = table.create(layers)
		for layer = 1, layers do
			local bottom = DEEP + (layer - 1) * VOXEL
			local isUnderWater = bottom < SeasonTestMap.Water
			local solidRow = table.create(rows, 0)
			local amountRow = table.create(rows, 0)
			local waterRow = table.create(rows, 0)
			for row = 1, rows do
				local amount = math.clamp((heights[row] - bottom) / VOXEL, 0, 1)
				if amount > 0 then
					solidRow[row] = slots[row]
					amountRow[row] = amount
				end
				if isUnderWater and amount < 1 then
					waterRow[row] = 1
				end
			end
			solidLayers[layer] = solidRow
			amountLayers[layer] = amountRow
			waterLayers[layer] = waterRow
		end
		solids[column] = solidLayers
		amounts[column] = amountLayers
		waters[column] = waterLayers
	end

	local reach = SeasonTestMap.Half + SeasonTestMap.Ridge
	local corner = SeasonTestMap.toWorld(
		Vector2.new(firstColumn * VOXEL - reach, firstRow * VOXEL - reach),
		DEEP
	)
	local region = Region3.new(corner, corner + Vector3.new(columns, layers, rows) * VOXEL)
	workspace.Terrain:WriteVoxelChannels(region, VOXEL, {
		SolidMaterialIndex = solids,
		SolidOccupancy = amounts,
		LiquidOccupancy = waters,
	})
end

--[[
	Writes the plan into the terrain, a piece at a time. Between two pieces it
	calls rest, so the server can go on with the game.
]]
function Module.build(plan: SeasonTestMap.Plan, rest: () -> ())
	local terrain = workspace.Terrain
	local width = 2 * (SeasonTestMap.Half + SeasonTestMap.Ridge)
	terrain:FillBlock(
		CFrame.new(SeasonTestMap.toWorld(Vector2.zero, (BOTTOM + DEEP) / 2)),
		Vector3.new(width, DEEP - BOTTOM, width),
		Enum.Material.Ground
	)
	for firstColumn = 0, plan.Side - 1, CHUNK do
		for firstRow = 0, plan.Side - 1, CHUNK do
			writeChunk(plan, firstColumn, firstRow)
			rest()
		end
	end
	terrain.WaterColor = Color3.fromRGB(34, 84, 104)
	terrain.WaterReflectance = 0.6
	terrain.WaterTransparency = 0.35
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 8
end

return Module
