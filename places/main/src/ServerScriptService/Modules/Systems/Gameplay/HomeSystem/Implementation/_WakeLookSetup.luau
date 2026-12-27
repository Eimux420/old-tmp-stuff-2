--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const SleepSigns = require("./SleepSigns")
const SurvivalClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const WakeLook = require("./WakeLook")

-- Roblox's camera keeps the way it looks, so a few frames are enough.
const FRAMES = 5

--[[
	Turns the camera when a player wakes up beside the stove, lies down in a bed, or gets
	up from it in the morning. A body that is moved doesn't turn its camera, so they
	would look the way they did before.
]]
local Module = {}

local function lookAsync()
	local look = Players.LocalPlayer:GetAttribute(WakeLook.Attribute)
	if typeof(look) ~= "Vector3" then
		return
	end
	for _ = 1, FRAMES do
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look)
		RunService.PreRender:Wait()
	end
end

function Module:Start()
	local player = Players.LocalPlayer
	player:GetAttributeChangedSignal(SleepSigns.InBed):Connect(function()
		if player:GetAttribute(SleepSigns.InBed) then
			lookAsync()
		end
	end)
	player:GetAttributeChangedSignal(SleepSigns.Asleep):Connect(function()
		if not player:GetAttribute(SleepSigns.Asleep) then
			lookAsync()
		end
	end)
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
