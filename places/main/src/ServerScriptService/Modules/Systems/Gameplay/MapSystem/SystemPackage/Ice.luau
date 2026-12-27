--!strict

const Shapes = require("./Shapes")

const Material = Enum.Material
const rgb = Color3.fromRGB

const THICKNESS = 2

type Look = { Material: Enum.Material, Colour: Color3, Surface: string }
-- Wind blows the snow off some of the ice.
const BARE: Look = { Material = Material.Ice, Colour = rgb(168, 204, 224), Surface = "Ice" }
const SNOWY: Look = { Material = Material.Glacier, Colour = rgb(206, 224, 238), Surface = "Ice" }
const SNOW: Look = { Material = Material.Snow, Colour = rgb(232, 240, 248), Surface = "FreshSnow" }

--[[
	The ice on a lake, in square sheets. The Surface attribute of a sheet is what
	wheels feel on it.
]]
local Module = {}

-- The tag of every sheet
Module.Tag = "LakeIce"

-- How much snow lies there. Pattern is the place on the map of this lake.
local function lookAt(pattern: Vector2): Look
	local cover = math.noise(pattern.X / 210, pattern.Y / 210, 4.4)
	if cover > 0.22 then
		return SNOW
	end
	return if cover > -0.05 then SNOWY else BARE
end

-- Lays a sheet whose top has its middle at a place.
function Module.lay(parent: Instance, top: Vector3, size: number, pattern: Vector2): Part
	local look = lookAt(pattern)
	local sheet = Shapes.box(
		parent,
		"Ice",
		Vector3.new(size, THICKNESS, size),
		CFrame.new(top - Vector3.new(0, THICKNESS / 2, 0)),
		look.Colour,
		look.Material
	)
	sheet.CastShadow = false
	sheet:SetAttribute("Surface", look.Surface)
	sheet:AddTag(Module.Tag)
	return sheet
end

return Module
