--!strict

const FrostRules = require("../../SystemPackage/FrostRules")
const NeedBar = require("./NeedBar")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const ICE = Color3.fromRGB(150, 214, 255)
const INSET = 5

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
	changes. It is the first of four.
]]
return function(): Instance
	return NeedBar({
		Name = "Warmth",
		Order = 1,
		Value = SurvivalClientService.Warmth,
		Colour = function()
			return if FrostRules.frost(warmth()) > 0 then ICE else Theme.Amber
		end,
		Icon = {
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
		},
	})
end
