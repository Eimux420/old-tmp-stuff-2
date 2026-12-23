--!strict

const Upright = require("./Upright")

-- A car that rolls over needs a moment to come to rest.
const LEANING_SECONDS = 1
const AIR_SECONDS = 3
const SPINNING_SECONDS = 10
-- Studs. A car that rocks in a hole moves less than that.
const PROGRESS = 6
-- A thumb on a pedal seldom reaches exactly 1.
const FULL_GAS = 0.9

export type Reading = {
	Frame: CFrame,
	-- Whether a wheel touches the ground
	HasGround: boolean,
	-- From 0 to 1
	Gas: number,
}

--[[
	Watches whether a car is stuck, by the three rules of file 01, section 9.2:
	it leans over, no wheel touches the ground, or it gets nowhere with full gas.
]]
local Module = {}
Module.__index = Module

export type StuckWatch = typeof(setmetatable(
	{} :: {
		_Leaning: number,
		_InAir: number,
		-- Seconds of full gas since the car was at _Place
		_Spinning: number,
		_Place: Vector3?,
	},
	Module
))

function Module.new(): StuckWatch
	return setmetatable({ _Leaning = 0, _InAir = 0, _Spinning = 0, _Place = nil }, Module)
end

--[[
	Whether the car is stuck now, dt seconds after the last look.
]]
function Module.Look(self: StuckWatch, reading: Reading, dt: number): boolean
	local isLeaning = Upright.leans(reading.Frame)
	self._Leaning = if isLeaning then self._Leaning + dt else 0
	self._InAir = if reading.HasGround then 0 else self._InAir + dt

	local position = reading.Frame.Position
	local place = self._Place
	if place == nil or (position - place).Magnitude > PROGRESS then
		self._Place = position
		self._Spinning = 0
	elseif reading.Gas >= FULL_GAS then
		self._Spinning += dt
	end
	return self._Leaning >= LEANING_SECONDS
		or self._InAir >= AIR_SECONDS
		or self._Spinning >= SPINNING_SECONDS
end

return Module
