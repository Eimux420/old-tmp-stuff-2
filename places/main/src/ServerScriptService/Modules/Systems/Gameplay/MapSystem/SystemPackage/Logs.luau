--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

const Shapes = require("./Shapes")

-- The finished one is as thick as the stove takes it, so it gets bigger here.
const MODEL = "log"
const MODEL_LENGTH, MODEL_WIDTH = 2, 0.7

const BARK = Color3.fromRGB(104, 78, 56)
const CUT = Color3.fromRGB(214, 180, 128)
-- How much of a cut end is bare wood
const BARE = 0.82

--[[
	How the logs look that Mirja buys: in the woodpile, in somebody's hands and on her rack.
]]
local Module = {}

-- In studs. Two of them have room behind each other in the van.
Module.Length, Module.Width = 2.6, 1

-- Puts one more into a parent, along the X of place, and gives its parts. Nothing collides
-- with them.
export type Builder = (parent: Instance, place: CFrame) -> { BasePart }

local function buildPlain(parent: Instance, place: CFrame): { BasePart }
	local wood = Enum.Material.Wood
	local bark = Shapes.bar(parent, "Bark", Module.Length, Module.Width, place, BARK, wood)
	local cut =
		Shapes.bar(parent, "Cut", Module.Length + 0.04, BARE * Module.Width, place, CUT, wood)
	cut.CastShadow = false
	for _, part in { bark, cut } do
		part.CanCollide = false
		part.CanQuery = false
	end
	return { bark, cut }
end

--[[
	Who builds many of them takes one builder for all.
]]
function Module.newBuilder(): Builder
	local copy = Finished.copier(MODEL)
	if copy == nil then
		return buildPlain
	end
	local thicker = Module.Width / MODEL_WIDTH
	local scale = Vector3.new(Module.Length / MODEL_LENGTH, thicker, thicker)
	return function(parent: Instance, place: CFrame): { BasePart }
		return copy(parent, place, scale)
	end
end

return Module
