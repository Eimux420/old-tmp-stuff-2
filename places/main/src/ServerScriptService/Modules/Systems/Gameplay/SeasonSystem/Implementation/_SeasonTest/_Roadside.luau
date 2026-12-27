--!strict

const GroundCatalog = require("../../SystemPackage/GroundCatalog")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

type Season = SeasonSharedService.Season

const Material = Enum.Material
const rgb = Color3.fromRGB

const SNOW = rgb(236, 242, 249)
const STRAW = rgb(214, 180, 92)
const REED = rgb(112, 138, 62)
const PLANKS = rgb(150, 116, 82)

const SEED = 78
const BANK_STEP = 20
const BANK_ROADS = { "LoopRoad", "FarmLane", "VillageStreet" }
const BALES = 40
const REED_STEP = 34
const STAND_ROWS = 5

-- What a snowbank or a straw bale can stand on
const OPEN_GROUND = { Field = true, ForestFloor = true, Shore = true, Bog = true }

--[[
	What stands beside the roads and on the shore: snowbanks in winter, straw
	bales and reeds in summer, the signs, and the grandstand, which people move
	from the lake to the gravel track each year.
]]
local Module = {}

local function isOpen(plan: SeasonTestMap.Plan, place: Vector2): boolean
	local slot = SeasonTestMap.getSlot(plan, place)
	local ground = if slot then GroundCatalog.getBySlot(slot) else nil
	return ground ~= nil and OPEN_GROUND[ground.Id] == true
end

local function standAt(place: Vector2, way: Vector3): CFrame
	return CFrame.lookAlong(SeasonTestMap.toWorld(place, SeasonTestMap.getHeight(place)), way)
end

local function newFolder(parent: Instance, name: string, season: Season): Folder
	local folder = Shapes.folder(parent, name)
	folder:AddTag(SeasonSharedService.Tags[season].Things)
	return folder
end

local function buildSnowbanks(parent: Instance, plan: SeasonTestMap.Plan)
	local random = Random.new(SEED)
	local banks = newFolder(parent, "Snowbanks", "Winter")
	for _, name in BANK_ROADS do
		local path = SeasonTestMap.Paths[name]
		for _, step in SeasonTestMap.walk(path, BANK_STEP) do
			for _, side in { -1, 1 } do
				local across = side * Vector2.new(-step.Way.Y, step.Way.X)
				local width = random:NextNumber(4.4, 6.4)
				local place = step.Place + across * (path.Width / 2 + width / 2 - 0.6)
				if isOpen(plan, place) then
					local way = Vector3.new(step.Way.X, 0, step.Way.Y)
					Shapes.bar(
						banks,
						"Snowbank",
						BANK_STEP + 3,
						width,
						standAt(place, way)
							* CFrame.new(0, -0.18 * width, 0)
							* CFrame.Angles(0, math.pi / 2, 0),
						SNOW,
						Material.Snow
					)
				end
			end
		end
	end
end

local function buildBales(parent: Instance, plan: SeasonTestMap.Plan)
	local random = Random.new(SEED)
	local field = GroundCatalog.getById("Field")
	assert(field, "The fields have a ground")
	local bales = newFolder(parent, "StrawBales", "Summer")
	local built = 0
	while built < BALES do
		local place = Vector2.new(random:NextNumber(60, 900), random:NextNumber(-800, 800))
		if SeasonTestMap.getSlot(plan, place) == field.Slot then
			built += 1
			Shapes.bar(
				bales,
				"StrawBale",
				4.6,
				5.4,
				standAt(place, Vector3.zAxis)
					* CFrame.new(0, 2.5, 0)
					* CFrame.Angles(0, random:NextNumber(0, math.pi), 0),
				STRAW,
				Material.Grass
			)
		end
	end
end

local function buildReeds(parent: Instance)
	local random = Random.new(SEED)
	local reeds = newFolder(parent, "Reeds", "Summer")
	for south = -1140, 1140, REED_STEP do
		local ramp, jetty = SeasonTestMap.Ramp, SeasonTestMap.Jetty
		if south > jetty.From.Y - 20 and south < ramp.To.Y + 20 then
			continue
		end
		for _ = 1, 5 do
			local place = Vector2.new(
				SeasonTestMap.getShore(south) - random:NextNumber(1, 9),
				south + random:NextNumber(-8, 8)
			)
			local blade = Shapes.post(
				reeds,
				"Reed",
				random:NextNumber(5, 8),
				0.35,
				standAt(place, Vector3.zAxis)
					* CFrame.Angles(
						random:NextNumber(-0.15, 0.15),
						0,
						random:NextNumber(-0.15, 0.15)
					),
				REED,
				Material.Grass
			)
			blade.CanCollide = false
			blade.CastShadow = false
		end
	end
end

-- A hut to fish from, out on the ice.
local function buildFishingHut(parent: Instance)
	local hut = newFolder(parent, "FishingHut", "Winter")
	local ground = CFrame.new(SeasonTestMap.toWorld(Vector2.new(-150, -110), SeasonTestMap.Ice))
		* CFrame.Angles(0, math.rad(-60), 0)
	const RED = rgb(150, 52, 40)
	Shapes.box(
		hut,
		"Hut",
		Vector3.new(9, 8, 8),
		ground * CFrame.new(0, 4, 0),
		RED,
		Material.WoodPlanks
	)
	Shapes.box(hut, "Door", Vector3.new(3, 6, 0.3), ground * CFrame.new(0, 3, -4.1), PLANKS)
	Shapes.box(
		hut,
		"Roof",
		Vector3.new(10.5, 1, 9.5),
		ground * CFrame.new(0, 8.4, 0),
		SNOW,
		Material.Snow
	)
end

local function buildSigns(parent: Instance)
	local function sign(text: string, east: number, south: number, way: Vector3)
		Shapes.sign(parent, text, standAt(Vector2.new(east, south), way), Vector2.new(12, 3))
	end
	sign("BOAT RAMP", 46, 38, -Vector3.zAxis)
	sign("VILLAGE", 268, 236, -Vector3.zAxis)
	sign("GRAVEL TRACK", 282, 590, -Vector3.zAxis)
	sign("BOG TRACK", 372, -575, Vector3.zAxis)
end

--[[
	Builds the grandstand and answers with it. Its pivot is on the ground in
	front of its lowest row, which looks along the pivot.
]]
local function buildStand(parent: Instance): Model
	local stand = Instance.new("Model")
	stand.Name = "Grandstand"
	for row = 1, STAND_ROWS do
		Shapes.box(
			stand,
			"Row",
			Vector3.new(44, 1.6 * row, 4),
			CFrame.new(0, 0.8 * row, 4 * row - 2),
			PLANKS:Lerp(Color3.new(1, 1, 1), row % 2 * 0.12),
			Material.WoodPlanks
		)
	end
	local back = 4 * STAND_ROWS
	for _, side in { -20, 0, 20 } do
		Shapes.post(
			stand,
			"Post",
			18,
			0.8,
			CFrame.new(side, 0, back + 0.4),
			rgb(84, 88, 96),
			Material.Metal
		)
	end
	Shapes.box(
		stand,
		"Roof",
		Vector3.new(46, 0.6, 16),
		CFrame.new(0, 18, back - 6) * CFrame.Angles(math.rad(-6), 0, 0),
		rgb(40, 74, 118),
		Material.Metal
	)
	stand.WorldPivot = CFrame.identity
	stand.Parent = parent
	return stand
end

-- Where the grandstand stands: by the ice in winter, by the track in summer
const STAND_PLACES = {
	Winter = standAt(Vector2.new(24, 96), -Vector3.xAxis),
	Summer = standAt(Vector2.new(76, 620), Vector3.xAxis),
}

function Module.placeStand(stand: Model, season: Season)
	stand:PivotTo(STAND_PLACES[season])
end

function Module.build(parent: Instance, plan: SeasonTestMap.Plan): Model
	buildSnowbanks(parent, plan)
	buildBales(parent, plan)
	buildReeds(parent)
	buildFishingHut(parent)
	buildSigns(parent)
	return buildStand(parent)
end

return Module
