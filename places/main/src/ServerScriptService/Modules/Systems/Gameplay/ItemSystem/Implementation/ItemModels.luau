--!strict

const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

const PlainParts = require("./PlainParts")

--[[
	The model of a loose part, by its part type: the finished one, or a plain
	block of about its size. Its outer side is +X, as on the finished ones
	(assets/models/Models done.md).
]]
local Module = {}

type Look = {
	Size: Vector3,
	Color: Color3,
	-- How it lies on the ground, when that is not upright
	Lies: CFrame?,
}

-- Those with a shape of their own
const SHAPED: { [string]: (() -> Model)? } = {
	wheel_steel = PlainParts.wheel,
	corner_front = PlainParts.corner,
}

const DARK = Color3.fromRGB(58, 60, 66)
const FLAT = CFrame.Angles(0, 0, math.pi / 2)

-- How the ones in SHAPED lie on the ground: on their inner side
const SHAPED_LIES = FLAT

-- In studs: right, up, back.
const LOOKS: { [string]: Look? } = {
	battery_std = { Size = Vector3.new(0.76, 0.67, 0.64), Color = Color3.fromRGB(38, 74, 132) },
	oilpump = { Size = Vector3.new(0.5, 0.5, 0.7), Color = Color3.fromRGB(150, 154, 162) },
	headgasket = { Size = Vector3.new(1.5, 0.08, 0.7), Color = Color3.fromRGB(176, 98, 52) },
	block_1300 = { Size = Vector3.new(1.6, 1.5, 2), Color = Color3.fromRGB(96, 98, 104) },
	head_1300 = { Size = Vector3.new(1.4, 0.6, 1.8), Color = Color3.fromRGB(164, 168, 176) },
	seat_front = { Size = Vector3.new(1.7, 2.6, 1.7), Color = Color3.fromRGB(122, 78, 48) },
	door = {
		Size = Vector3.new(0.4, 3.69, 4.14),
		Color = Color3.fromRGB(206, 104, 40),
		Lies = FLAT,
	},
}

-- A part without a look of its own is a cube. This many studs for the cube
-- root of a kilogram makes the lighter ones about as big as they are.
const CUBE = 0.42
const SMALLEST, LARGEST = 0.4, 2.5
-- How far from the middle of the outer side its bolts are, for its size.
const BOLT_RING = 0.3

local function lookOf(partType: Parts.PartType): Look
	local look = LOOKS[partType.Id]
	if look then
		return look
	end
	local side = math.clamp(CUBE * partType.Mass ^ (1 / 3), SMALLEST, LARGEST)
	return { Size = Vector3.one * side, Color = DARK }
end

local function addPoint(root: BasePart, name: string, place: CFrame)
	local point = Instance.new("Attachment")
	point.Name = name
	point.CFrame = place
	point.Parent = root
end

-- The bolts go in a ring on the outer side, and look out of it.
local function addBolts(root: BasePart, count: number)
	local radius = BOLT_RING * math.min(root.Size.Y, root.Size.Z)
	for bolt = 1, count do
		local angle = 2 * math.pi * (bolt - 0.5) / count
		local at = Vector3.new(root.Size.X / 2, radius * math.cos(angle), radius * math.sin(angle))
		addPoint(root, `Bolt{bolt}`, CFrame.lookAlong(at, Vector3.xAxis))
	end
end

local function boltCount(partType: Parts.PartType): number
	local count = 0
	for _, bolts in partType.Bolts do
		count += bolts.Count
	end
	return count
end

-- Whether a finished model has the points that fitting needs.
local function isWhole(model: Model, bolts: number): boolean
	local root = model.PrimaryPart
	return root ~= nil
		and root:FindFirstChild("Mount") ~= nil
		and (bolts == 0 or root:FindFirstChild(`Bolt{bolts}`) ~= nil)
		and root:FindFirstChild(`Bolt{bolts + 1}`) == nil
end

local function buildPlain(partType: Parts.PartType): Model
	local look = lookOf(partType)
	local model = Models.block(look.Size, look.Color, Vector3.zero)
	local root = model.PrimaryPart :: BasePart
	addPoint(root, "Mount", CFrame.identity)
	addBolts(root, boltCount(partType))
	-- Low in the hands and with the outer side to the player, so it hides
	-- little of what they look at
	local hold = CFrame.new(0, -0.3 - look.Size.Y / 4, -1 - look.Size.X / 2 - look.Size.Z / 4)
	model:SetAttribute("Hold", hold * CFrame.Angles(0, -math.pi / 2, 0))
	return model
end

local function build(partType: Parts.PartType): Model
	local shape = SHAPED[partType.Id]
	return if shape then shape() else buildPlain(partType)
end

function Module.build(id: string): Model
	local partType = Parts.Types[id]
	assert(partType, `there is no part type {id}`)
	local model = Models:Get(id, function(): Model
		return build(partType)
	end)
	if not isWhole(model, boltCount(partType)) then
		warn(
			`[Items] The model {id} lacks its Mount or a bolt point, so a plain block stands for it`
		)
		model:Destroy()
		model = build(partType)
	end
	local look = LOOKS[id]
	local lies = if SHAPED[id] then SHAPED_LIES elseif look then look.Lies else nil
	if lies then
		model:SetAttribute("Lies", lies)
	end
	return model
end

return Module
