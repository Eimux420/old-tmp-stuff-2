--!strict

const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, spring = Vide.create, Vide.spring

-- Seconds until the screen is white, and until it is clear again
const FADE = 2
const SNOW = Color3.fromRGB(242, 247, 252)

--[[
	The white screen between fainting and waking up at home.
]]
return function(): Instance
	local white = spring(function()
		return if SurvivalClientService.IsOut() then 1 else 0
	end, FADE)
	return create("ScreenGui")({
		Name = "Faint",
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		-- Over everything
		DisplayOrder = 100,
		Enabled = function()
			return white() > 0.01
		end,
		create("TextLabel")({
			Name = "White",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = SNOW,
			BackgroundTransparency = function()
				return 1 - white()
			end,
			Font = Theme.Bold,
			Text = function()
				return if SurvivalClientService.IsStarved() then "Too hungry" else "Frozen stiff"
			end,
			TextColor3 = Theme.DarkWords,
			TextTransparency = function()
				return 1 - white()
			end,
			TextSize = 36,
		}),
	} :: any)
end
