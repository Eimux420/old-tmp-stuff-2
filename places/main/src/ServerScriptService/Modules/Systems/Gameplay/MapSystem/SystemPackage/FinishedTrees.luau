--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)

type Season = SeasonSharedService.Season

export type Tree = {
	-- On the ground
	Place: CFrame,
	Height: number,
	Width: number,
	IsBirch: boolean,
	-- Whether players come so close that it needs its details
	IsNear: boolean,
}
export type Plant = (parent: Instance, tree: Tree) -> ()

type Species = {
	Names: { string },
	-- What lies on it or hangs in it, as a model of its own
	Crowns: { [Season]: string },
	-- The height of a tree with this many studs is the height of the model.
	Height: number,
	-- Its top is this much higher than its Height says, as in the plain ones.
	Above: number,
}

const SPRUCE: Species = {
	Names = { "spruce_a", "spruce_b", "spruce_c" },
	Crowns = { Winter = "_snow" },
	Height = 39,
	Above = 4,
}
const BIRCH: Species = {
	Names = { "birch_a", "birch_b" },
	Crowns = { Summer = "_leaves" },
	Height = 35,
	Above = 0,
}
const FAR: { [Season]: string } = { Winter = "_far_winter", Summer = "_far_summer" }
-- How wide the models are
const WIDTH = 15

--[[
	Puts the finished trees into the forest. A near one is the tree and what lies
	on it. A far one is one mesh with fewer than 30 triangles.
]]
local Module = {}

local function speciesOf(tree: Tree): Species
	return if tree.IsBirch then BIRCH else SPRUCE
end

-- What a tree with this name is put together from
local function piecesOf(species: Species, name: string, isNear: boolean, season: Season): { string }
	if not isNear then
		return { name .. FAR[season] }
	end
	const crown = species.Crowns[season]
	return if crown then { name, name .. crown } else { name }
end

--[[
	The names of the models that this tree is put together from. The same tree gets
	the same ones each time.
]]
function Module.names(tree: Tree, season: Season): { string }
	const species, place = speciesOf(tree), tree.Place.Position
	const dice = math.floor(place.X) * 7 + math.floor(place.Z) * 13
	return piecesOf(species, species.Names[dice % #species.Names + 1], tree.IsNear, season)
end

--[[
	How much bigger than its model this tree is.
]]
function Module.scale(tree: Tree): Vector3
	const species, wide = speciesOf(tree), tree.Width / WIDTH
	return Vector3.new(wide, (tree.Height + species.Above) / species.Height, wide)
end

--[[
	Whether every model for this season is in the game.
]]
function Module.has(season: Season): boolean
	for _, species in { SPRUCE, BIRCH } do
		for _, name in species.Names do
			for _, isNear in { true, false } do
				for _, piece in piecesOf(species, name, isNear, season) do
					if not Models:Has(piece) then
						return false
					end
				end
			end
		end
	end
	return true
end

--[[
	Plants finished trees, one after another. Each model is made ready when the
	first tree needs it.
]]
function Module.new(season: Season): Plant
	const copiers: { [string]: Finished.Copy } = {}
	return function(parent: Instance, tree: Tree)
		for index, name in Module.names(tree, season) do
			const copy = copiers[name] or assert(Finished.copier(name), `there is no {name}`)
			copiers[name] = copy
			for _, part in copy(parent, tree.Place, Module.scale(tree)) do
				-- The snow lies on the branches, so its shadow is in theirs.
				part.CastShadow = tree.IsNear and (index == 1 or season == "Summer")
			end
		end
	end
end

return Module
