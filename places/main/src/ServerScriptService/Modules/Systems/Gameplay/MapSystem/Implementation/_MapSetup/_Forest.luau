--!strict

const ClosedRoads = require("./_ClosedRoads")
const Ground = require("./_Ground")
const Land = require("./_Land")
const Rocks = require("./_Rocks")
const Trees = require("../../SystemPackage/Trees")
const Woodpile = require("./_Woodpile")

const SEED = 1995
const SPACING = 36
const MOST_MOVED = 13
-- Trees that players come close to have their details.
const NEAR = 130
-- No tree stands closer to a road or a plot.
const FREE = 34
const BIRCH_PART = 0.18

--[[
	The winter forest beside the roads. It has no summer copy yet, because the
	first version of the game stays in winter.
]]
local Module = {}

local function plant(tile: Land.Tile, random: Random): { Trees.Tree }
	local trees: { Trees.Tree } = {}
	local corner = Land.Tile * Vector2.new(tile.X, tile.Z)
	for east = SPACING / 2, Land.Tile, SPACING do
		for south = SPACING / 2, Land.Tile, SPACING do
			local moved = Vector2.new(random:NextNumber(-1, 1), random:NextNumber(-1, 1))
			local place = corner + Vector2.new(east, south) + MOST_MOVED * moved
			local size, kind = random:NextNumber(), random:NextNumber()
			local distance = Ground.getDistance(place)
			local height, slot = Ground.read(place)
			if
				slot == Ground.ForestSlot
				and distance > FREE
				and not ClosedRoads.covers(place)
				and not Rocks.covers(place)
				and not Woodpile.covers(place)
			then
				table.insert(trees, {
					Place = CFrame.new(place.X, height - 0.6, place.Y)
						* CFrame.Angles(0, 6 * size, 0),
					Height = 26 + 18 * size,
					Width = 12 + 6 * kind,
					IsBirch = kind < BIRCH_PART,
					IsNear = distance < NEAR,
				})
			end
		end
	end
	return trees
end

-- Plants the forest, calls rest between two pieces, and answers with the number
-- of trees.
function Module.build(parent: Instance, rest: () -> ()): number
	local random = Random.new(SEED)
	local count = 0
	for _, tile in Land.getTiles() do
		local trees = plant(tile, random)
		if #trees > 0 then
			Trees.build(parent, `Forest_{tile.X}_{tile.Z}`, trees, "Winter")
			count += #trees
		end
		rest()
	end
	return count
end

return Module
