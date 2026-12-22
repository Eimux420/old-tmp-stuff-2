--!strict

const GroundCatalog = require("../../SystemPackage/GroundCatalog")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const Shapes = require("./_Shapes")

type Season = SeasonSharedService.Season

type Tree = {
	-- On the ground
	Place: CFrame,
	Height: number,
	Width: number,
	IsBirch: boolean,
	-- Whether players come so close that it needs its details
	IsNear: boolean,
}

const Material = Enum.Material
const rgb = Color3.fromRGB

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

const BARK = rgb(88, 66, 50)
const BIRCH_BARK = rgb(222, 218, 208)
const SNOW = rgb(234, 241, 248)
const COLOURS = {
	Winter = { Needles = rgb(52, 74, 64), Far = rgb(150, 172, 176), Twigs = rgb(146, 128, 126) },
	Summer = { Needles = rgb(54, 92, 48), Far = rgb(58, 96, 52), Leaves = rgb(118, 160, 66) },
}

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

local function finish(part: BasePart, isNear: boolean)
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = isNear
end

local function buildSpruce(parent: Instance, tree: Tree, season: Season)
	local colours = COLOURS[season]
	local place, height, width = tree.Place, tree.Height, tree.Width
	if not tree.IsNear then
		local size = Vector3.new(width * 1.3, height, width * 1.3)
		local at = place * CFrame.new(0, height / 2, 0)
		finish(Shapes.cone(parent, "Spruce", size, at, colours.Far, Material.Grass), false)
		return
	end
	Shapes.post(parent, "Trunk", 6, 1.3, place, BARK, Material.Wood)
	local low = Vector3.new(width, height * 0.7, width)
	finish(
		Shapes.cone(
			parent,
			"Spruce",
			low,
			place * CFrame.new(0, 4 + low.Y / 2, 0),
			colours.Needles,
			Material.Grass
		),
		true
	)
	local high = Vector3.new(width * 0.74, height * 0.62, width * 0.74)
	local top = place * CFrame.new(0, 4 + height - high.Y / 2, 0)
	if season == "Winter" then
		finish(Shapes.cone(parent, "Snow", high, top, SNOW, Material.Snow), true)
	else
		local colour = colours.Needles:Lerp(Color3.new(1, 1, 1), 0.08)
		finish(Shapes.cone(parent, "Spruce", high, top, colour, Material.Grass), true)
	end
end

local function buildBirch(parent: Instance, tree: Tree, season: Season)
	local place, height, width = tree.Place, tree.Height * 0.8, tree.Width
	Shapes.post(parent, "Birch", height * 0.85, 0.9, place, BIRCH_BARK, Material.Wood)
	local crown = Vector3.one * width * 0.95
	local at = place * CFrame.new(0, height * 0.74, 0)
	if season == "Winter" then
		-- Bare twigs look like a haze from some steps away.
		local haze = Shapes.ball(parent, "Twigs", crown, at, COLOURS.Winter.Twigs)
		haze.Transparency = 0.7
		finish(haze, false)
		return
	end
	finish(
		Shapes.ball(parent, "Leaves", crown, at, COLOURS.Summer.Leaves, Material.LeafyGrass),
		tree.IsNear
	)
	if tree.IsNear then
		finish(
			Shapes.ball(
				parent,
				"Leaves",
				crown * 0.75,
				at * CFrame.new(1.5, width * 0.45, 1),
				COLOURS.Summer.Leaves:Lerp(Color3.new(1, 1, 1), 0.1),
				Material.LeafyGrass
			),
			true
		)
	end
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
			local model = Instance.new("Model")
			model.Name = `{season}Forest_{tile.X}_{tile.Z}`
			for _, tree in trees do
				if tree.IsBirch then
					buildBirch(model, tree, season)
				else
					buildSpruce(model, tree, season)
				end
			end
			model:AddTag(SeasonSharedService.Tags[season].Far)
			model.Parent = parent
			rest()
		end
	end
	return count
end

return Module
