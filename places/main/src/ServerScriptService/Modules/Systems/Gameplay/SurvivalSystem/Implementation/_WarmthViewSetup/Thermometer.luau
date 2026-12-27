--!strict

const Picture = require("@game/ServerScriptService/Modules/Shared/Look/Picture")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, spring = Vide.create, Vide.spring

const SIZE = Sheet.sizeOf("Thermometer")
-- Where the red column is in the picture. It starts in the bulb, and all of it is
-- a full bar.
const RED = Color3.fromRGB(196, 40, 27)
const MIDDLE, BOTTOM, WIDTH = 17, 126, 7
const IN_BULB, FULL = 6, 100.8
-- Seconds that a change takes to show
const SOFTNESS = 0.6

local Module = {}

--[[
	How wide it is at this height.
]]
function Module.widthAt(height: number): number
	return height * SIZE.X / SIZE.Y
end

--[[
	A component, the thermometer that shows how warm the player is. It fills its
	parent.
]]
function Module.thermometer(): Instance
	local warmth = spring(function()
		return math.clamp((SurvivalClientService.Warmth() or 0) / 100, 0, 1)
	end, SOFTNESS)
	return create("Frame")({
		Name = "Thermometer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Picture.picture("Thermometer"),
		create("Frame")({
			Name = "Column",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(MIDDLE / SIZE.X, BOTTOM / SIZE.Y),
			Size = function()
				return UDim2.fromScale(WIDTH / SIZE.X, (IN_BULB + FULL * warmth()) / SIZE.Y)
			end,
			BackgroundColor3 = RED,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		} :: any),
	} :: any)
end

return Module
