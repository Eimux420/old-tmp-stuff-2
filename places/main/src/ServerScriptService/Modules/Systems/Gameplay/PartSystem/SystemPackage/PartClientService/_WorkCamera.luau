--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

--[[
	The close camera of Work mode. It looks at one point and moves around it on
	a ball, always from the side the bolts face. UseSystem has taken the camera
	from Roblox meanwhile.
]]
local Module = {}
Module.__index = Module

-- A narrow view shows a small thing large without bending its edges.
const FIELD_OF_VIEW = 45
const OPEN_TIME = 0.45
-- How far the camera goes round from straight ahead, in radians.
const MOST_SIDEWAYS = math.rad(75)
const LOWEST, HIGHEST = math.rad(-18), math.rad(70)
-- The view it opens with: a little from the side and from above, so a flat
-- part still shows its depth.
const FIRST_SIDEWAYS, FIRST_UP = math.rad(-16), math.rad(12)
const NEAREST, FARTHEST = 2, 9
-- How quickly the camera follows the controls, per second.
const FOLLOW = 14

export type WorkCamera = typeof(setmetatable(
	{} :: {
		Target: Vector3,
		Ahead: CFrame, -- looks out of the bolts, level with the ground
		-- Where the camera is, and where the controls want it.
		Sideways: number,
		Up: number,
		Distance: number,
		WantSideways: number,
		WantUp: number,
		WantDistance: number,
		OpenedAt: number,
		-- The view to come from and to go back to.
		StartPlace: CFrame,
		StartFieldOfView: number,
	},
	Module
))

--[[
	Starts from where the camera is. target is the point to look at, out the way
	the bolts face, and distance how far away to start. view is the way from
	target to where the camera goes first, for a place that has a best one.
]]
function Module.new(target: Vector3, out: Vector3, distance: number, view: Vector3?): WorkCamera
	local camera = workspace.CurrentCamera
	local ahead = view or out
	local level = Vector3.new(ahead.X, 0, ahead.Z)
	-- Bolts that look straight up have no side of their own, so the camera
	-- stays on the side it comes from.
	if level.Magnitude < 0.2 then
		local toCamera = camera.CFrame.Position - target
		level = Vector3.new(toCamera.X, 0, toCamera.Z)
	end
	if level.Magnitude < 0.01 then
		level = Vector3.zAxis
	end
	local start = math.clamp(distance, NEAREST, FARTHEST)
	local sideways, up = FIRST_SIDEWAYS, FIRST_UP
	if view then
		sideways = 0
		up = math.clamp(math.asin(view.Unit.Y), LOWEST, HIGHEST)
	end
	return setmetatable({
		Target = target,
		Ahead = CFrame.lookAlong(target, level),
		Sideways = sideways,
		Up = up,
		Distance = start,
		WantSideways = sideways,
		WantUp = up,
		WantDistance = start,
		OpenedAt = os.clock(),
		StartPlace = camera.CFrame,
		StartFieldOfView = camera.FieldOfView,
	}, Module)
end

function Module.Turn(self: WorkCamera, sideways: number, up: number)
	self.WantSideways = math.clamp(self.WantSideways + sideways, -MOST_SIDEWAYS, MOST_SIDEWAYS)
	self.WantUp = math.clamp(self.WantUp + up, LOWEST, HIGHEST)
end

-- A factor below 1 goes nearer.
function Module.Zoom(self: WorkCamera, factor: number)
	self.WantDistance = math.clamp(self.WantDistance * factor, NEAREST, FARTHEST)
end

--[[
	Moves the camera on. lower is how far under the middle of the screen the
	target shows, in pixels.
]]
function Module.Step(self: WorkCamera, dt: number, lower: number)
	local camera = workspace.CurrentCamera
	local follow = 1 - math.exp(-FOLLOW * dt)
	self.Sideways += (self.WantSideways - self.Sideways) * follow
	self.Up += (self.WantUp - self.Up) * follow
	self.Distance += (self.WantDistance - self.Distance) * follow

	local turned = self.Ahead * CFrame.Angles(0, self.Sideways, 0) * CFrame.Angles(self.Up, 0, 0)
	-- What a pixel is at the target. A camera that goes up sees it lower.
	local pixel = 2 * math.tan(math.rad(FIELD_OF_VIEW / 2)) * self.Distance / camera.ViewportSize.Y
	local place = CFrame.lookAt(turned * Vector3.new(0, 0, -self.Distance), self.Target)
		* CFrame.new(0, lower * pixel, 0)
	local opened = if Screen.isCalm()
		then 1
		else math.clamp((os.clock() - self.OpenedAt) / OPEN_TIME, 0, 1)
	local eased = 1 - (1 - opened) ^ 3
	camera.CFrame = self.StartPlace:Lerp(place, eased)
	camera.FieldOfView = math.lerp(self.StartFieldOfView, FIELD_OF_VIEW, eased)
end

--[[
	Looks again the way the player looked before. Roblox's camera goes on from
	there.
]]
function Module.Close(self: WorkCamera)
	workspace.CurrentCamera.CFrame = self.StartPlace
end

return Module
