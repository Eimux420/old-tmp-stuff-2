--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const StarterGui = game:GetService("StarterGui")

-- Where the driver first looks: ahead, and down at the dials.
const LOOK_DOWN = math.rad(-14)
const THIRD_PERSON_ZOOM = 13
-- The camera script takes over new zoom limits within a few frames.
const ZOOM_SECONDS = 0.2
-- Beside the driver's door, on the ground.
const GET_OUT_AT = CFrame.new(-4.2, 1, 0)

type Sitting = {
	Humanoid: Humanoid,
	Seat: Seat,
	-- The view the driver walked up with, and how far away the camera was.
	CameraMode: Enum.CameraMode,
	Zoom: number,
	WasChatOpen: boolean,
}

--[[
	What the driver's seat changes for this player: first person, no jumping out
	by accident, no thumbstick under the controls and no chat window over them.
	All of it is set back when they get out.
]]
local Module = {}

local sitting: Sitting? = nil
local isFirstPerson = true
-- The player's own limits, while a zoom holds the camera at one distance.
local ownLimits: NumberRange? = nil

-- An open chat window lies over "Get out" and takes its clicks. Both calls
-- fail while Roblox still loads the chat.
local function isChatOpen(): boolean
	local isRead, isOpen = pcall(function(): any
		return StarterGui:GetCore("ChatActive")
	end)
	return isRead and isOpen == true
end

local function setChatOpen(isOpen: boolean)
	pcall(function()
		StarterGui:SetCore("ChatActive", isOpen)
	end)
end

local function endZoom()
	local own = ownLimits
	if own == nil then
		return
	end
	ownLimits = nil
	local player = Players.LocalPlayer
	player.CameraMinZoomDistance = own.Min
	player.CameraMaxZoomDistance = own.Max
end

-- Only its limits move Roblox's own camera nearer or further. The player gets
-- their own limits back, because the view on foot may have set them.
local function zoomTo(distance: number)
	endZoom()
	local player = Players.LocalPlayer
	local own = NumberRange.new(player.CameraMinZoomDistance, player.CameraMaxZoomDistance)
	ownLimits = own
	local zoom = math.clamp(distance, own.Min, own.Max)
	player.CameraMinZoomDistance = zoom
	player.CameraMaxZoomDistance = zoom
	task.delay(ZOOM_SECONDS, endZoom)
end

local function look(seat: Seat)
	local camera = workspace.CurrentCamera
	local ahead = (seat.CFrame * CFrame.Angles(LOOK_DOWN, 0, 0)).LookVector
	camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, ahead)
end

local function setView(isFirst: boolean)
	isFirstPerson = isFirst
	Players.LocalPlayer.CameraMode = if isFirst
		then Enum.CameraMode.LockFirstPerson
		else Enum.CameraMode.Classic
	if not isFirst then
		zoomTo(THIRD_PERSON_ZOOM)
	end
end

--[[
	Called once this player sits in the seat.
]]
function Module.sit(seat: Seat)
	local humanoid = seat.Occupant
	if humanoid == nil then
		return
	end
	local camera = workspace.CurrentCamera
	sitting = {
		Humanoid = humanoid,
		Seat = seat,
		CameraMode = Players.LocalPlayer.CameraMode,
		Zoom = (camera.CFrame.Position - camera.Focus.Position).Magnitude,
		WasChatOpen = isChatOpen(),
	}
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	GuiService.TouchControlsEnabled = false
	setChatOpen(false)
	setView(true)
	look(seat)
end

--[[
	Called once this player is out of the seat, however that happened.
]]
function Module.leave()
	local old = sitting
	if old == nil then
		return
	end
	sitting = nil
	GuiService.TouchControlsEnabled = true
	if old.WasChatOpen then
		setChatOpen(true)
	end
	Players.LocalPlayer.CameraMode = old.CameraMode
	if old.CameraMode == Enum.CameraMode.Classic then
		zoomTo(old.Zoom)
	end

	local humanoid = old.Humanoid
	local character = humanoid.Parent
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	if humanoid.Health > 0 and character ~= nil and character:IsA("Model") then
		-- Roblox leaves the character standing on the seat.
		character:PivotTo(old.Seat.CFrame * GET_OUT_AT)
	end
end

function Module.getOut()
	if sitting then
		sitting.Humanoid.Sit = false
	end
end

function Module.switchView()
	if sitting then
		setView(not isFirstPerson)
	end
end

return Module
