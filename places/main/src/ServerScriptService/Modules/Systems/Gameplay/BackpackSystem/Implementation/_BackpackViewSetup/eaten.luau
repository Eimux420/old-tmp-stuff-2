--!strict

const TweenService = game:GetService("TweenService")

const BackpackSharedService = require("../../SystemPackage/BackpackSharedService")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const EATEN = TweenInfo.new(BackpackSharedService.EatSeconds, Enum.EasingStyle.Linear)

--[[
	How much of the portion is eaten, from 0 to 1, for as long as the player eats. It is
	a Vide source to read, for the yellow pen on a strip of tape.
]]
return function(isEating: () -> boolean): () -> number
	const part = Vide.source(0)
	const value = Instance.new("NumberValue")
	value.Changed:Connect(part)
	const tween = TweenService:Create(value, EATEN, { Value = 1 })
	Vide.cleanup(function()
		tween:Destroy()
		value:Destroy()
	end)
	Vide.effect(function()
		tween:Cancel()
		value.Value = 0
		if isEating() then
			tween:Play()
		end
	end)
	return part
end
