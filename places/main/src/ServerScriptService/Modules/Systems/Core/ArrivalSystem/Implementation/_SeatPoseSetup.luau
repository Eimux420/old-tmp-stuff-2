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

local function watchAsync(body: Model)
	local humanoid = body:WaitForChild("Humanoid", LONGEST_WAIT)
	local animate = body:WaitForChild("Animate", LONGEST_WAIT)
	if animate == nil or humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	animate:WaitForChild("sit", LONGEST_WAIT)
	humanoid:WaitForChild("Animator", LONGEST_WAIT)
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
