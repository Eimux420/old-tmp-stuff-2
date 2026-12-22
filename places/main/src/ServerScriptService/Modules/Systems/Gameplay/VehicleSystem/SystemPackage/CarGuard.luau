--!strict

const Units = require("./Units")

-- A car may go this much faster than its top speed, downhill for example, and
-- every car this many m/s.
const SPEED_MARGIN = 1.3
const LEAST_LIMIT = 60 / 3.6
-- Radians per second, and for how many seconds
const MOST_SPIN = 12
const SPIN_SECONDS = 0.3
-- Nearly three times what the hardest crash of the authority test gave a car
const WILD_SPIN = 30
-- Over a bad connection the car's place stands still for a moment and then
-- jumps. That is fine for as far as the car gets in this many seconds.
const HICCUP_SECONDS = 0.5
-- A connection that is gone for longer excuses more, up to this many seconds.
const MOST_CUT_OFF_SECONDS = 3
-- Studs per second. While no news comes from the device, the car keeps the
-- speed it had, and its place doesn't change by a digit.
const CUT_OFF_SPEED = 5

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
		-- How long its connection was gone, less the time since then
		_CutOffSeconds: number,
		_SpinSeconds: number,
	},
	Module
))

-- False for infinite numbers, and for those that aren't numbers at all.
local function isReal(value: Vector3): boolean
	return value.Magnitude < math.huge
end

-- Falling is no cheat, and it takes a car past every limit within a second.
local function withoutFall(way: Vector3): Vector3
	return Vector3.new(way.X, math.max(way.Y, 0), way.Z)
end

-- The top speed is in m/s.
function Module.new(frame: CFrame, topSpeed: number): CarGuard
	local limit = math.max(topSpeed * SPEED_MARGIN, LEAST_LIMIT) / Units.MetresPerStud
	return setmetatable({
		GoodFrame = frame,
		_Limit = limit,
		_Place = frame.Position,
		_Reserve = limit * HICCUP_SECONDS,
		_CutOffSeconds = 0,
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
	local way = place - self._Place
	self._Place = place
	local isCutOff = way == Vector3.zero and velocity.Magnitude > CUT_OFF_SPEED
	self._CutOffSeconds =
		math.clamp(self._CutOffSeconds + (if isCutOff then dt else -dt), 0, MOST_CUT_OFF_SECONDS)
	self._Reserve = math.min(
		self._Reserve + self._Limit * dt - withoutFall(way).Magnitude,
		self._Limit * (HICCUP_SECONDS + self._CutOffSeconds)
	)
	self._SpinSeconds = if spin.Magnitude > MOST_SPIN then self._SpinSeconds + dt else 0
	if
		withoutFall(velocity).Magnitude > self._Limit
		or self._Reserve < 0
		or self._SpinSeconds >= SPIN_SECONDS
		or spin.Magnitude > WILD_SPIN
	then
		return false
	end
	if self._SpinSeconds == 0 then
		self.GoodFrame = frame
	end
	return true
end

return Module
