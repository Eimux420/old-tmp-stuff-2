--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const FirstLook = require("./FirstLook")

-- Roblox turns its camera behind a new body only if the body is there in time, and
-- often it isn't. It keeps the way the camera looks, so a few frames are enough.
const FRAMES = 5
const LONGEST_WAIT = 10

--[[
	Turns the camera the way a new body looks, so a player who comes into the world
	at the gate sees the farm and not a fence post.
]]
local Module = {}

local function lookAsync(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", LONGEST_WAIT)
	local root = character:WaitForChild("HumanoidRootPart", LONGEST_WAIT)
	local latest = os.clock() + LONGEST_WAIT
	while workspace.CurrentCamera.CameraSubject ~= humanoid and os.clock() < latest do
		RunService.PreRender:Wait()
	end
	local look = player:GetAttribute(FirstLook.Attribute)
	if root == nil or typeof(look) ~= "Vector3" then
		return
	end
	for _ = 1, FRAMES do
		if player.Character ~= character then
			return
		end
		local camera = workspace.CurrentCamera
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, look)
		RunService.PreRender:Wait()
	end
end

function Module:Start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(function(character: Model)
		lookAsync(player, character)
	end)
	if player.Character then
		task.spawn(lookAsync, player, player.Character)
	end
end

return Module
