--!strict

const GroundCatalog = require("../../SystemPackage/GroundCatalog")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const Trees =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Trees")

type Season = SeasonSharedService.Season

type Tree = Trees.Tree

const SEED = 1995
const SPACING = 27
const MOST_MOVED = 9
-- Trees keep this far from everything that is no forest.
const FREE = 9
-- Studs along the side of the piece of forest that is one model
const TILE = 256
-- Past the map's edge only the outline of the forest shows.
const EDGE = SeasonTestMap.Half - 60
const BIRCH_PART = 0.2

--[[
	The forests, planted twice: a copy with snow and bare birches for winter,
	and a green one for summer. A piece of forest is one model, so the turn
	moves a few models and no single trees.
]]
local Module = {}

local function isForest(plan: SeasonTestMap.Plan, place: Vector2, floor: number): boolean
	for _, step in { Vector2.zero, Vector2.xAxis, -Vector2.xAxis, Vector2.yAxis, -Vector2.yAxis } do
		if SeasonTestMap.getSlot(plan, place + FREE * step) ~= floor then
			return false
		end
	end
	return true
end

-- Every tree, by the piece of forest it stands in. The key is a Vector3,
-- because two Vector2 with the same numbers are two keys.
local function plant(plan: SeasonTestMap.Plan): { [Vector3]: { Tree } }
	local floor = GroundCatalog.getById("ForestFloor")
	assert(floor, "The forest has a ground")
	local random = Random.new(SEED)
	local tiles: { [Vector3]: { Tree } } = {}
	local reach = SeasonTestMap.Half + SeasonTestMap.Ridge - FREE - MOST_MOVED
	for east = -reach, reach, SPACING do
		for south = -reach, reach, SPACING do
			local place = Vector2.new(east, south)
				+ Vector2.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1)) * MOST_MOVED
			local size, kind = random:NextNumber(), random:NextNumber()
			local isNear = math.max(math.abs(place.X), math.abs(place.Y)) < EDGE - 250
			if isForest(plan, place, floor.Slot) then
				local tile = Vector3.new(place.X // TILE, 0, place.Y // TILE)
				local trees = tiles[tile] or {}
				tiles[tile] = trees
				local ground = SeasonTestMap.toWorld(place, SeasonTestMap.getHeight(place) - 0.6)
				table.insert(trees, {
					Place = CFrame.new(ground) * CFrame.Angles(0, 6 * size, 0),
					Height = 24 + 16 * size,
					Width = 11 + 5 * kind,
					IsBirch = kind < BIRCH_PART,
					IsNear = isNear,
				})
			end
		end
	end
	return tiles
end

--[[
	Plants every forest in both copies, and calls rest between two pieces.
	Answers with the number of trees in one copy.
]]
function Module.build(parent: Instance, plan: SeasonTestMap.Plan, rest: () -> ()): number
	local count = 0
	local seasons: { Season } = { "Winter", "Summer" }
	for tile, trees in plant(plan) do
		count += #trees
		for _, season: Season in seasons do
			Trees.build(parent, `{season}Forest_{tile.X}_{tile.Z}`, trees, season)
			rest()
		end
	end
	return count
end

return Module
