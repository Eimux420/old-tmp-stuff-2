--!strict

const FrostRules = require("../../SystemPackage/FrostRules")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const ICE = Color3.fromRGB(150, 214, 255)
const INSET = 5
const BAR_HEIGHT = 8

local function warmth(): number
	return SurvivalClientService.Warmth() or 0
end

local function arrows(): string
	-- A full bar can't climb, and an empty one can't fall.
	local count = FrostRules.arrows(SurvivalClientService.Change())
	if count > 0 then
		return if warmth() < 100 then string.rep("▲\n", count) else ""
	end
	return string.rep("▼\n", -count)
end

--[[
	The warmth bar: a snowflake, how full it is, and arrows for how fast it
	changes. It is the first of four, each as wide as a finger.
]]
return function(): Instance
	return create("Frame")({
		Name = "Warmth",
		Size = UDim2.fromOffset(Theme.Finger, Theme.Finger),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = function()
			return Screen.seeThrough(Theme.PanelTransparency)
		end,
		Visible = function()
			return SurvivalClientService.Warmth() ~= nil
		end,
		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("TextLabel")({
			Name = "Snowflake",
			Position = UDim2.fromOffset(INSET, 2),
			Size = UDim2.fromOffset(24, 28),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			Text = "❄",
			TextColor3 = ICE,
			TextSize = 24,
		}),
		create("TextLabel")({
			Name = "Arrows",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -INSET, 0, 2),
			Size = UDim2.fromOffset(12, 28),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			LineHeight = 0.8,
			Text = arrows,
			TextColor3 = function()
				return if SurvivalClientService.Change() > 0 then Theme.Amber else ICE
			end,
			TextSize = 10,
		}),
		create("Frame")({
			Name = "Bar",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -INSET),
			Size = UDim2.new(1, -2 * INSET, 0, BAR_HEIGHT),
			BackgroundColor3 = Theme.Raised,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(warmth() / 100, 1)
				end,
				BackgroundColor3 = function()
					return if FrostRules.frost(warmth()) > 0 then ICE else Theme.Amber
				end,
				create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			} :: any),
		} :: any),
	} :: any)
end
