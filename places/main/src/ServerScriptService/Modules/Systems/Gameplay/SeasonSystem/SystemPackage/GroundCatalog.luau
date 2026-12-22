--!strict

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season

export type Look = {
	Material: Enum.Material,
	Colour: Color3,
	-- What the wheels feel, by its name in GripCatalog
	Surface: string,
}

export type Ground = {
	Id: string,
	-- The number of its terrain slot. 23 to 63 are free for our own.
	Slot: number,
	Winter: Look,
	Summer: Look,
}

const Material = Enum.Material
const rgb = Color3.fromRGB

const FRESH_SNOW: Look =
	{ Material = Material.Snow, Colour = rgb(238, 243, 250), Surface = "FreshSnow" }
const PACKED_SNOW: Look =
	{ Material = Material.Glacier, Colour = rgb(206, 218, 232), Surface = "PackedSnow" }
const STREET: Look =
	{ Material = Material.Asphalt, Colour = rgb(86, 88, 94), Surface = "DryAsphalt" }
const CONCRETE: Look =
	{ Material = Material.Concrete, Colour = rgb(140, 138, 130), Surface = "DryAsphalt" }

-- By level, from 1 (a soft top) to 3 (a mud hole)
const MUD: { Look } = {
	{ Material = Material.Ground, Colour = rgb(104, 80, 54), Surface = "Mud1" },
	{ Material = Material.Mud, Colour = rgb(86, 64, 44), Surface = "Mud2" },
	{ Material = Material.Mud, Colour = rgb(62, 46, 32), Surface = "Mud3" },
}

--[[
	Every kind of ground, with its look in both seasons (file 06, section 12.3).
	Each has a terrain slot of its own, also where two look the same in one
	season: the turn changes the slots and never repaints the terrain.
]]
local Module = {}

Module.List = {
	{
		Id = "LoopRoad",
		Slot = 23,
		Winter = PACKED_SNOW,
		Summer = { Material = Material.Asphalt, Colour = rgb(74, 76, 82), Surface = "DryAsphalt" },
	},
	{
		Id = "Lane",
		Slot = 24,
		Winter = PACKED_SNOW,
		Summer = { Material = Material.Ground, Colour = rgb(156, 134, 104), Surface = "Gravel" },
	},
	{
		Id = "DerelictLane",
		Slot = 25,
		Winter = FRESH_SNOW,
		Summer = { Material = Material.Ground, Colour = rgb(112, 102, 62), Surface = "Soil" },
	},
	{
		Id = "BogTrack",
		Slot = 26,
		Winter = PACKED_SNOW,
		Summer = { Material = Material.Ground, Colour = rgb(84, 66, 48), Surface = "Soil" },
	},
	{
		Id = "Bog",
		Slot = 27,
		Winter = FRESH_SNOW,
		Summer = { Material = Material.Mud, Colour = rgb(74, 70, 42), Surface = "Mud3" },
	},
	{
		Id = "Field",
		Slot = 28,
		Winter = FRESH_SNOW,
		Summer = { Material = Material.Grass, Colour = rgb(104, 146, 62), Surface = "Soil" },
	},
	{
		Id = "ForestFloor",
		Slot = 29,
		Winter = FRESH_SNOW,
		Summer = { Material = Material.LeafyGrass, Colour = rgb(86, 110, 56), Surface = "Soil" },
	},
	{
		Id = "Shore",
		Slot = 30,
		Winter = FRESH_SNOW,
		Summer = { Material = Material.Sand, Colour = rgb(204, 184, 142), Surface = "Soil" },
	},
	{
		Id = "GravelTrack",
		Slot = 31,
		Winter = FRESH_SNOW,
		Summer = {
			Material = Material.Ground,
			Colour = rgb(178, 158, 124),
			Surface = "LooseGravel",
		},
	},
	{ Id = "VillageStreet", Slot = 32, Winter = STREET, Summer = STREET },
	{ Id = "FactoryRoad", Slot = 33, Winter = CONCRETE, Summer = CONCRETE },
	-- A stretch of lane that gets muddy. A slot of its own lets the mud show.
	{
		Id = "MuddyLane",
		Slot = 34,
		Winter = PACKED_SNOW,
		Summer = { Material = Material.Ground, Colour = rgb(156, 134, 104), Surface = "Gravel" },
	},
} :: { Ground }

const bySlot: { [number]: Ground? } = {}
const byId: { [string]: Ground? } = {}
for _, ground in Module.List do
	bySlot[ground.Slot] = ground
	byId[ground.Id] = ground
end

function Module.getBySlot(slot: number): Ground?
	return bySlot[slot]
end

function Module.getById(id: string): Ground?
	return byId[id]
end

--[[
	What a kind of ground is in a season, with mud of a level from 0 to 3 on it.
	Mud comes in summer only: a road's snow is no ground of its own.
]]
function Module.getLook(ground: Ground, season: Season, mud: number): Look
	if season == "Winter" then
		return ground.Winter
	end
	return MUD[math.min(mud, #MUD)] or ground.Summer
end

return Module
