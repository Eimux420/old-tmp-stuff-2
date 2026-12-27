--!strict

const FinishedTrees = require("./FinishedTrees")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes = require("./Shapes")

type Season = SeasonSharedService.Season

export type Tree = FinishedTrees.Tree

const Material = Enum.Material
const rgb = Color3.fromRGB

const BARK = rgb(88, 66, 50)
const BIRCH_BARK = rgb(222, 218, 208)
const SNOW = rgb(234, 241, 248)
const COLOURS = {
	Winter = { Needles = rgb(52, 74, 64), Far = rgb(150, 172, 176), Twigs = rgb(146, 128, 126) },
	Summer = { Needles = rgb(54, 92, 48), Far = rgb(58, 96, 52), Leaves = rgb(118, 160, 66) },
}

--[[
	Trees with snow and bare birches in winter, and green ones in summer. They are
	made of plain shapes while the finished models are not in the game.
]]
local Module = {}

local function finish(part: BasePart, isNear: boolean)
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = isNear
end

-- The part of a tree that a car or a player bumps into, or nothing for a spruce
-- far away
local function buildTrunk(parent: Instance, tree: Tree): Part?
	if tree.IsBirch then
		local height = tree.Height * 0.8 * 0.85
		return Shapes.post(parent, "Birch", height, 0.9, tree.Place, BIRCH_BARK, Material.Wood)
	elseif tree.IsNear then
		return Shapes.post(parent, "Trunk", 6, 1.3, tree.Place, BARK, Material.Wood)
	end
	return nil
end

-- Finished models stop nobody, so a clear trunk stands in each of them.
local function buildClearTrunk(parent: Instance, tree: Tree)
	local trunk = buildTrunk(parent, tree)
	if trunk then
		trunk.Name = "ClearTrunk"
		trunk.Transparency = 1
		trunk.CastShadow = false
	end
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
	local trunk = buildTrunk(parent, tree)
	if trunk then
		-- It stands in the shadow of its own crown.
		trunk.CastShadow = false
	end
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
	local trunk = buildTrunk(parent, tree)
	if trunk then
		trunk.CastShadow = tree.IsNear
	end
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
	Builds the trees of one piece of forest as one model, so the turn of the
	year moves a few models and no single trees.
]]
function Module.build(parent: Instance, name: string, trees: { Tree }, season: Season): Model
	local model = Instance.new("Model")
	model.Name = name
	const plant = if FinishedTrees.has(season) then FinishedTrees.new(season) else nil
	for _, tree in trees do
		if plant then
			plant(model, tree)
			buildClearTrunk(model, tree)
		elseif tree.IsBirch then
			buildBirch(model, tree, season)
		else
			buildSpruce(model, tree, season)
		end
	end
	model:AddTag(SeasonSharedService.Tags[season].Far)
	model.Parent = parent
	return model
end

return Module
