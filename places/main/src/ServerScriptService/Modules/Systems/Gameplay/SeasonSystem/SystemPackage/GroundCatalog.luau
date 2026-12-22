--!strict

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season

export type Look = {
	Colour: Color3,
	-- What the wheels feel, by its name in GripCatalog
	Surface: string,
	-- The MaterialVariant that draws it, from src/MaterialService. Without one
	-- the ground shows the pattern of its own material. Ours have no pictures
	-- and draw one plain colour: for each set of pictures Studio stores a file
	-- in the developer's account.
	Variant: string?,
}

export type Ground = {
	Id: string,
	-- The number of its terrain slot, from 23 to 42 (see getNextSlot)
	Slot: number,
	-- What the slot is made of, all year
	Material: Enum.Material,
	Winter: Look,
	Summer: Look,
}

const Material = Enum.Material
const rgb = Color3.fromRGB

const STREET: Look = { Colour = rgb(86, 88, 94), Surface = "DryAsphalt" }
const CONCRETE: Look = { Colour = rgb(140, 138, 130), Surface = "DryAsphalt" }

-- Slots 23 to 63 are free for our own, enough for two for each ground.
const NEXT_SLOT = 20

-- By level, from 1 (a soft top) to 3 (a mud hole)
const MUD: { Look } = {
	{ Colour = rgb(104, 80, 54), Surface = "Mud1" },
	{ Colour = rgb(82, 60, 40), Surface = "Mud2" },
	{ Colour = rgb(58, 42, 28), Surface = "Mud3" },
}

-- A slot only takes variants of its own material, so there is one snow for each
-- material that it lies on.
local function snowOn(material: Enum.Material, colour: Color3, surface: string): Look
	return { Colour = colour, Surface = surface, Variant = `SnowOn{material.Name}` }
end

local function freshSnowOn(material: Enum.Material): Look
	return snowOn(material, rgb(238, 243, 250), "FreshSnow")
end

local function packedSnowOn(material: Enum.Material): Look
	return snowOn(material, rgb(206, 218, 232), "PackedSnow")
end

--[[
	Every kind of ground, with its look in both seasons (file 06, section 12.3).
	Each has a terrain slot of its own, also where two look the same in one
	season: the turn paints the slots and never the terrain.

	A ground keeps its material all year, and only what is painted on it turns.
	Roblox can crash when a slot gets another material while somebody plays
	(docs/specs/season-test.md).

	The material has to be one that Roblox draws smooth. Concrete, Brick and
	WoodPlanks stand in whole blocks of 4 studs, and Rock, Slate, Basalt,
	Cobblestone, CrackedLava and Ice are rough.
]]
local Module = {}

Module.List = {
	{
		Id = "LoopRoad",
		Slot = 23,
		Material = Material.Asphalt,
		Winter = packedSnowOn(Material.Asphalt),
		Summer = { Colour = rgb(74, 76, 82), Surface = "DryAsphalt" },
	},
	{
		Id = "Lane",
		Slot = 24,
		Material = Material.Ground,
		Winter = packedSnowOn(Material.Ground),
		Summer = { Colour = rgb(156, 134, 104), Surface = "Gravel" },
	},
	{
		Id = "DerelictLane",
		Slot = 25,
		Material = Material.Ground,
		Winter = freshSnowOn(Material.Ground),
		Summer = { Colour = rgb(112, 102, 62), Surface = "Soil" },
	},
	{
		Id = "BogTrack",
		Slot = 26,
		Material = Material.Ground,
		Winter = packedSnowOn(Material.Ground),
		Summer = { Colour = rgb(84, 66, 48), Surface = "Soil" },
	},
	{
		Id = "Bog",
		Slot = 27,
		Material = Material.Mud,
		Winter = freshSnowOn(Material.Mud),
		Summer = { Colour = rgb(74, 70, 42), Surface = "Mud3" },
	},
	{
		Id = "Field",
		Slot = 28,
		Material = Material.Grass,
		Winter = freshSnowOn(Material.Grass),
		Summer = { Colour = rgb(104, 146, 62), Surface = "Soil" },
	},
	{
		Id = "ForestFloor",
		Slot = 29,
		Material = Material.LeafyGrass,
		Winter = freshSnowOn(Material.LeafyGrass),
		Summer = { Colour = rgb(86, 110, 56), Surface = "Soil" },
	},
	{
		Id = "Shore",
		Slot = 30,
		Material = Material.Sand,
		Winter = freshSnowOn(Material.Sand),
		Summer = { Colour = rgb(204, 184, 142), Surface = "Soil" },
	},
	{
		Id = "GravelTrack",
		Slot = 31,
		Material = Material.Ground,
		Winter = freshSnowOn(Material.Ground),
		Summer = { Colour = rgb(178, 158, 124), Surface = "LooseGravel" },
	},
	{
		Id = "VillageStreet",
		Slot = 32,
		Material = Material.Asphalt,
		Winter = STREET,
		Summer = STREET,
	},
	{
		Id = "FactoryRoad",
		Slot = 33,
		Material = Material.Asphalt,
		Winter = CONCRETE,
		Summer = CONCRETE,
	},
	-- A stretch of lane that gets muddy. A slot of its own lets the mud show.
	{
		Id = "MuddyLane",
		Slot = 34,
		Material = Material.Ground,
		Winter = packedSnowOn(Material.Ground),
		Summer = { Colour = rgb(156, 134, 104), Surface = "Gravel" },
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
	The ground's second slot, which holds its look of the coming season. No
	terrain is painted with it (SeasonGround.loadNext).
]]
function Module.getNextSlot(ground: Ground): number
	return ground.Slot + NEXT_SLOT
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
