--!strict

const Players = game:GetService("Players")

const FadingBody = require("./_FadingBody")

--[[
	The view while walking: through the player's own eyes, or from behind
	them, one press apart (Questions to decide, 8). It only tells Roblox's own
	camera how to follow. A seat and Work mode bring their own cameras.
]]
local Module = {}

-- How near and how far the view from behind may go, in studs.
const NEAREST, FARTHEST = 8, 16
const IN_THE_HEAD = 0.5

local isBehind = false

function Module:IsBehind(): boolean
	return isBehind
end

function Module:SetBehind(isNowBehind: boolean)
	isBehind = isNowBehind
	FadingBody:Watch(isNowBehind)
	local player = Players.LocalPlayer
	if isNowBehind then
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMaxZoomDistance = FARTHEST
		-- The camera is in the head, and this pushes it out.
		player.CameraMinZoomDistance = NEAREST
	else
		player.CameraMinZoomDistance = IN_THE_HEAD
		player.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end

return Module
