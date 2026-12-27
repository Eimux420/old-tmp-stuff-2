--!strict

const Players = game:GetService("Players")

const bendLegs = require("../SystemPackage/bendLegs")
const watchSeat = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/watchSeat"
)

--[[
	Lets the player's own body sit in every seat, also in the one that it arrives in. The others
	see it too, because a player's own device moves their body for all.
]]
local Module = {}

const LONGEST_WAIT = 30

--[[
	Waits until Roblox's Animate script of this body has started. That script first ends every
	animation of its body, so a body that sat before would stand up again. Then it plays the way
	a body stands, and that is the sign that it is done.
]]
local function waitForAnimateAsync(animator: Animator)
	if #animator:GetPlayingAnimationTracks() == 0 then
		animator.AnimationPlayed:Wait()
	end
end

local function watchAsync(body: Model)
	local humanoid = body:WaitForChild("Humanoid", LONGEST_WAIT)
	local animate = body:WaitForChild("Animate", LONGEST_WAIT)
	if animate == nil or humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	local animator = humanoid:WaitForChild("Animator", LONGEST_WAIT)
	if animator == nil or not animator:IsA("Animator") then
		return
	end
	-- A body reaches a slow device piece by piece. bendLegs needs the animation itself.
	local poses = animate:WaitForChild("sit", LONGEST_WAIT)
	if poses then
		poses:WaitForChild("SitAnim", LONGEST_WAIT)
	end
	waitForAnimateAsync(animator)
	local sitting: AnimationTrack? = nil
	watchSeat(humanoid, function(seat: BasePart?)
		if sitting then
			sitting:Stop()
			sitting:Destroy()
		end
		sitting = if seat then bendLegs(body) else nil
	end)
end

function Module:Start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(watchAsync)
	if player.Character then
		-- It can wait for the body's pieces, and that must not hold up the other modules.
		task.spawn(watchAsync, player.Character)
	end
end

return Module
