--!strict

const TweenService = game:GetService("TweenService")

const NeedBar = require("./NeedBar")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const BOWL = Color3.fromRGB(214, 176, 128)
const SOUP = Color3.fromRGB(176, 96, 52)
const PULSE = TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
const LARGEST = 1.25

-- Grows and shrinks what it stands in for as long as the player is hungry.
local function pulse(): Instance
	local scale = Instance.new("UIScale")
	local tween = TweenService:Create(scale, PULSE, { Scale = LARGEST })
	Vide.cleanup(function()
		tween:Destroy()
	end)
	Vide.effect(function()
		if SurvivalClientService.HungerStage() ~= "Fed" and not Screen.isCalm() then
			tween:Play()
		else
			tween:Cancel()
			scale.Scale = 1
		end
	end)
	return scale
end

-- A bowl from the side: the soup on top of half a circle
local function bowl(): Instance
	return create("Frame")({
		Name = "Bowl",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 17),
		Size = UDim2.fromOffset(26, 18),
		BackgroundTransparency = 1,
		pulse(),
		create("Frame")({
			Name = "Half",
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.fromOffset(26, 13),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			create("Frame")({
				Name = "Round",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = BOWL,
				create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
			}),
		}),
		create("Frame")({
			Name = "Soup",
			Size = UDim2.fromOffset(26, 6),
			BackgroundColor3 = SOUP,
			create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		}),
	} :: any)
end

--[[
	The hunger bar: a bowl, and how full the player is. The bowl pulses once they
	should eat, and the bar turns red when they are so hungry that they walk slower.
]]
return function(): Instance
	return NeedBar({
		Name = "Hunger",
		Order = 2,
		Value = SurvivalClientService.Hunger,
		Colour = function()
			return if SurvivalClientService.HungerStage() == "Starving" then Theme.Red else BOWL
		end,
		Icon = { bowl() },
	})
end
