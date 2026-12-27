--!strict

const Players = game:GetService("Players")

const SurvivalClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const WakeLook = require("./WakeLook")
const turnCameraAsync = require("./turnCameraAsync")

-- Turns the camera to the stove when a player wakes up beside it.
local Module = {}

local function lookAsync()
	local look = Players.LocalPlayer:GetAttribute(WakeLook.Attribute)
	if typeof(look) == "Vector3" then
		turnCameraAsync(look)
	end
end

function Module:Start()
	local wasOut = false
	Vide.root(function()
		Vide.effect(function()
			local isOut = SurvivalClientService.IsOut()
			if wasOut and not isOut then
				task.spawn(lookAsync)
			end
			wasOut = isOut
		end)
	end)
end

return Module
