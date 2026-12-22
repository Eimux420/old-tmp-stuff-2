--!strict

const Units = require("./Units")

-- A car may go this much faster than its top speed, downhill for example, and
-- every car this many m/s.
const SPEED_MARGIN = 1.3
const LEAST_LIMIT = 60 / 3.6
-- Radians per second, and for how many seconds
const MOST_SPIN = 12
const SPIN_SECONDS = 0.3
-- Over a bad connection the car's place stands still for a moment and then
-- jumps. That is fine for as far as the car gets in this many seconds.
const HICCUP_SECONDS = 0.5

--[[
	Watches a car that a player's device moves. The server can't work out where
	that car should be, so it checks that a car could get there, and keeps the
	last place where all was well.
]]
local Module = {}
Module.__index = Module

export type CarGuard = typeof(setmetatable(
	{} :: {
		GoodFrame: CFrame,
		-- Studs per second
		_Limit: number,
		_Place: Vector3,
		-- Studs that the car may still jump at once
		_Reserve: number,
		_SpinSeconds: number,
	},
	Module
))

-- False for infinite numbers, and for those that aren't numbers at all.
local function isReal(value: Vector3): boolean
	return value.Magnitude < math.huge
end

-- The top speed is in m/s.
function Module.new(frame: CFrame, topSpeed: number): CarGuard
	local limit = math.max(topSpeed * SPEED_MARGIN, LEAST_LIMIT) / Units.MetresPerStud
	return setmetatable({
		GoodFrame = frame,
		_Limit = limit,
		_Place = frame.Position,
		_Reserve = limit * HICCUP_SECONDS,
		_SpinSeconds = 0,
	}, Module)
end

-- Whether the car is still in order, dt seconds after the last check.
function Module.Check(
	self: CarGuard,
	frame: CFrame,
	velocity: Vector3,
	spin: Vector3,
	dt: number
): boolean
	local place = frame.Position
	if not (isReal(place) and isReal(velocity) and isReal(spin)) then
		return false
	end
	local moved = (place - self._Place).Magnitude
	self._Place = place
	self._Reserve = math.min(self._Reserve + self._Limit * dt, self._Limit * HICCUP_SECONDS) - moved
	self._SpinSeconds = if spin.Magnitude > MOST_SPIN then self._SpinSeconds + dt else 0
	if
		velocity.Magnitude > self._Limit
		or self._Reserve < 0
		or self._SpinSeconds >= SPIN_SECONDS
	then
		return false
	end
	if self._SpinSeconds == 0 then
		self.GoodFrame = frame
	end
	return true
end

return Module
