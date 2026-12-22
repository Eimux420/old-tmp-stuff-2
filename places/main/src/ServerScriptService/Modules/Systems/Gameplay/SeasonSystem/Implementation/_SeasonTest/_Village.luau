--!strict

const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const Shapes = require("./_Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const WHITE = rgb(238, 236, 228)
const SNOW = rgb(240, 245, 251)
const STONE = rgb(122, 120, 116)
const ROOF = rgb(70, 66, 68)
const GLASS = rgb(255, 226, 150)
const RED = rgb(138, 44, 36)
const HOUSE_COLOURS = {
	RED,
	rgb(214, 174, 92),
	rgb(108, 134, 148),
	rgb(206, 200, 186),
	rgb(98, 118, 88),
	rgb(168, 92, 60),
}

const ROOF_THICKNESS = 0.6
const SNOW_THICKNESS = 1.1
const OVERHANG = 1.4
-- Studs from the middle of the street to the middle of a house
const FROM_STREET = 36
const HOUSES = 12

export type House = {
	Size: Vector3,
	-- How much higher the ridge is than the walls
	Rise: number,
	Colour: Color3,
	-- Whether a wide gate takes the place of the door and the windows
	HasGate: boolean?,
}

--[[
	The farm yard, and the houses along the village street. The snow on each
	roof is a model of its own, so a house stays the same thing all year.
]]
local Module = {}

-- One slab for each side of a roof, lift studs above its slope.
local function coverRoof(
	parent: Instance,
	name: string,
	house: House,
	place: CFrame,
	lift: number,
	thickness: number,
	colour: Color3,
	material: Enum.Material
)
	local size = house.Size
	local tilt = math.atan2(house.Rise, size.Z / 2)
	local length = size.Z / 2 / math.cos(tilt) + OVERHANG
	for side = 0, 1 do
		Shapes.box(
			parent,
			name,
			Vector3.new(size.X + 2 * OVERHANG, thickness, length),
			place
				* CFrame.Angles(0, side * math.pi, 0)
				* CFrame.new(0, size.Y + house.Rise / 2, -size.Z / 4)
				* CFrame.Angles(-tilt, 0, 0)
				* CFrame.new(0, lift + thickness / 2, -OVERHANG / 2),
			colour,
			material
		)
	end
end

local function buildFront(model: Model, house: House, place: CFrame)
	local size = house.Size
	local front = -size.Z / 2 - 0.15
	if house.HasGate then
		local gate = Vector3.new(math.min(size.X * 0.5, 14), size.Y * 0.8, 0.3)
		local at = place * CFrame.new(0, gate.Y / 2, front)
		Shapes.box(model, "Gate", gate, at, rgb(92, 34, 28), Material.WoodPlanks)
		return
	end
	local door = place * CFrame.new(0, 3.6, front)
	Shapes.box(model, "Door", Vector3.new(3.4, 7, 0.3), door, rgb(72, 54, 42), Material.Wood)
	Shapes.box(
		model,
		"Step",
		Vector3.new(5, 0.6, 3),
		place * CFrame.new(0, 0.3, front - 1.4),
		STONE,
		Material.Concrete
	)
	for _, side in { -1, 1 } do
		for _, face in { 0, math.pi } do
			local at = place
				* CFrame.Angles(0, face, 0)
				* CFrame.new(side * size.X * 0.31, size.Y * 0.52, front)
			Shapes.box(model, "Frame", Vector3.new(4.4, 4.4, 0.2), at, WHITE)
			local pane = Shapes.box(
				model,
				"Window",
				Vector3.new(3.6, 3.6, 0.2),
				at * CFrame.new(0, 0, -0.1),
				GLASS,
				Material.Neon
			)
			pane.CastShadow = false
		end
	end
end

--[[
	Builds a house with its door to the front of place, on the ground there.
	The snow on its roof goes next to it, as a model that leaves in summer.
]]
function Module.buildHouse(parent: Instance, name: string, house: House, place: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	local size = house.Size
	Shapes.box(
		model,
		"Foundation",
		Vector3.new(size.X + 0.6, 3, size.Z + 0.6),
		place * CFrame.new(0, -1.2, 0),
		STONE,
		Material.Concrete
	)
	model.PrimaryPart = Shapes.box(
		model,
		"Walls",
		size,
		place * CFrame.new(0, size.Y / 2, 0),
		house.Colour,
		Material.WoodPlanks
	)
	for side = 0, 1 do
		Shapes.wedge(
			model,
			"Gable",
			Vector3.new(size.X, house.Rise, size.Z / 2),
			place
				* CFrame.Angles(0, side * math.pi, 0)
				* CFrame.new(0, size.Y + house.Rise / 2, -size.Z / 4),
			house.Colour,
			Material.WoodPlanks
		)
	end
	for _, east in { -1, 1 } do
		for _, south in { -1, 1 } do
			Shapes.box(
				model,
				"Corner",
				Vector3.new(0.9, size.Y, 0.9),
				place * CFrame.new(east * size.X / 2, size.Y / 2, south * size.Z / 2),
				WHITE,
				Material.Wood
			)
		end
	end
	coverRoof(model, "Roof", house, place, 0, ROOF_THICKNESS, ROOF, Material.Slate)
	buildFront(model, house, place)

	local chimney = place * CFrame.new(size.X * 0.22, size.Y + house.Rise + 0.6, size.Z * 0.08)
	Shapes.box(
		model,
		"Chimney",
		Vector3.new(2.2, 5, 2.2),
		chimney,
		rgb(116, 70, 58),
		Material.Brick
	)
	model.Parent = parent

	local snow = Instance.new("Model")
	snow.Name = `SnowOn{name}`
	coverRoof(snow, "Snow", house, place, ROOF_THICKNESS, SNOW_THICKNESS, SNOW, Material.Snow)
	Shapes.box(
		snow,
		"Snow",
		Vector3.new(2.6, 0.8, 2.6),
		chimney * CFrame.new(0, 2.8, 0),
		SNOW,
		Material.Snow
	)
	snow:AddTag(SeasonSharedService.Tags.Winter.Far)
	snow.Parent = parent
	return model
end

local function buildStreet(parent: Instance)
	local steps = SeasonTestMap.walk(SeasonTestMap.Paths.VillageStreet, 4)
	for number = 1, HOUSES do
		local pair = math.ceil(number / 2)
		local side = if number % 2 == 0 then 1 else -1
		-- The first pair keeps clear of the loop road.
		local part = 0.16 + 0.8 * (pair - 1) / (HOUSES / 2 - 1)
		local step = steps[math.round(part * (#steps - 1)) + 1]
		local across = side * Vector2.new(-step.Way.Y, step.Way.X)
		local place = SeasonTestMap.toWorld(
			step.Place + across * FROM_STREET,
			SeasonTestMap.getHeight(step.Place + across * FROM_STREET)
		)
		Module.buildHouse(parent, `House{number}`, {
			Size = Vector3.new(28 + 4 * (number % 3), 11 + number % 2 * 2, 21),
			Rise = 8 + number % 3,
			Colour = HOUSE_COLOURS[(number * 5) % #HOUSE_COLOURS + 1],
		}, CFrame.lookAlong(place, Vector3.new(-across.X, 0, -across.Y)))
	end
end

local function onLand(east: number, south: number, way: Vector3): CFrame
	local place = Vector2.new(east, south)
	return CFrame.lookAlong(SeasonTestMap.toWorld(place, SeasonTestMap.getHeight(place)), way)
end

local function buildFarm(parent: Instance)
	Module.buildHouse(parent, "FarmHouse", {
		Size = Vector3.new(34, 12, 22),
		Rise = 9,
		Colour = rgb(214, 174, 92),
	}, onLand(96, 48, -Vector3.zAxis))
	Module.buildHouse(parent, "Barn", {
		Size = Vector3.new(34, 15, 28),
		Rise = 11,
		Colour = RED,
		HasGate = true,
	}, onLand(176, -34, Vector3.zAxis))
	Module.buildHouse(parent, "Shed", {
		Size = Vector3.new(14, 8, 12),
		Rise = 4.5,
		Colour = RED,
		HasGate = true,
	}, onLand(74, -44, Vector3.xAxis))
end

function Module.build(parent: Instance)
	buildFarm(parent)
	buildStreet(parent)
end

return Module
