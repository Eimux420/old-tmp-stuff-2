--!strict

const TweenService = game:GetService("TweenService")

const NeedLooks = require("../../SystemPackage/NeedLooks")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const PULSE = TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
const LARGEST = 1.2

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

--[[
	A component, the slice of bread that shows how full the player is. There is
	less and less of it, and it pulses once they should eat. It fills its parent.
]]
return function(): Instance
	local function shown(property: string): () -> unknown
		return function()
			local slice = NeedLooks.slice(SurvivalClientService.Hunger() or 100)
			return Sheet.show(slice)[property]
		end
	end
	return create("ImageLabel")({
		Name = "Bread",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = Sheet.Image,
		ImageRectOffset = shown("ImageRectOffset"),
		ImageRectSize = shown("ImageRectSize"),
		pulse(),
	} :: any)
end
