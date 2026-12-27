--!strict

const Players = game:GetService("Players")

const SleepSigns = require("./SleepSigns")
const turnCameraAsync = require("./turnCameraAsync")
const watchSeat = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/watchSeat"
)

--[[
	The body of somebody in a bed, on their own device. It lies flat on its back, its eyes
	look into the room, and it stands at the foot of the bed as soon as it gets up, with
	the doorway before it.
]]
local Module = {}

const IN_THE_HEAD = 0.5
-- From the middle of the head to the eyes. For somebody on their back, ahead is up.
const EYES = Vector3.new(0, 0, -0.6)

-- Ends what lying in a bed began
local endLying: (() -> ())? = nil

-- A seat bends the knees. The way a body stands, played over that, makes it lie flat.
-- Everybody sees it, because a player's own device moves their body for all.
local function lieFlat(character: Model, humanoid: Humanoid): AnimationTrack?
	local animator = humanoid:FindFirstChildOfClass("Animator")
	local animate = character:FindFirstChild("Animate")
	local idle = if animate then animate:FindFirstChild("idle") else nil
	local standing = if idle then idle:FindFirstChildOfClass("Animation") else nil
	if animator == nil or standing == nil then
		return nil
	end
	local track = animator:LoadAnimation(standing)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = true
	track:Play()
	return track
end

-- A body that leaves a seat while it lies swings up so fast that it can fall over.
local function standUp(character: Model, humanoid: Humanoid, place: CFrame)
	local root = humanoid.RootPart
	if root and humanoid.Health > 0 then
		character:PivotTo(place)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		task.spawn(turnCameraAsync, place.LookVector)
	end
end

-- The view from behind would have the wall in the way.
local function beginLying(character: Model, humanoid: Humanoid, seat: BasePart, getUpAt: CFrame)
	local player = Players.LocalPlayer
	local track = lieFlat(character, humanoid)
	local mode, nearest = player.CameraMode, player.CameraMinZoomDistance
	player.CameraMinZoomDistance = IN_THE_HEAD
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	humanoid.CameraOffset = EYES
	-- The seat lies on its back too, so its top points to the pillow.
	task.spawn(turnCameraAsync, -seat.CFrame.UpVector)
	endLying = function()
		humanoid.CameraOffset = Vector3.zero
		player.CameraMode = mode
		player.CameraMinZoomDistance = nearest
		if track then
			track:Stop()
			track:Destroy()
		end
		standUp(character, humanoid, getUpAt)
	end
end

local function stopLying()
	local stop = endLying
	if stop then
		endLying = nil
		stop()
	end
end

local function watchAsync(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 30)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	watchSeat(humanoid, function(seat: BasePart?)
		stopLying()
		local getUpAt = if seat then seat:GetAttribute(SleepSigns.GetUpAt) else nil
		if seat and typeof(getUpAt) == "CFrame" then
			beginLying(character, humanoid, seat, getUpAt)
		end
	end)
end

function Module:Start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(watchAsync)
	player.CharacterRemoving:Connect(stopLying)
	if player.Character then
		-- It can wait for the humanoid, and that must not hold up the other modules.
		task.spawn(watchAsync, player.Character)
	end
end

return Module
