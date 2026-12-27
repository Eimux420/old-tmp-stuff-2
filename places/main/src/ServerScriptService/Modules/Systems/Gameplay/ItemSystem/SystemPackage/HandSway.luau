--!strict

--[[
	How a thing moves in the hands of whoever carries it: it stays behind when the body
	turns, dips with the steps, and comes up from below when it was just taken. The
	heavier it is, the more of all that.
]]
local Module = {}
Module.__index = Module

-- From this many kg on, a thing is as heavy as it gets. Something that weighs nothing
-- still moves this much of what the heaviest does.
const HEAVIEST = 30
const LEAST = 0.2

-- The spring that brings a thing back before the body: how quick it is for something
-- light and something heavy, in radians a second, and how soon it rests
const QUICK, SLOW = 18, 8
const REST = 0.6
-- The most that something heavy stays behind, in radians
const FURTHEST = math.rad(12)
-- A longer frame counts as this many seconds, or the spring would fly apart.
const LONGEST = 1 / 20

-- How deep something heavy dips with a step, and how long a step is, in studs
const DIP, STEP = 0.1, 4
-- With this many studs a second the steps are as deep as they get.
const WALK = 8
const STEPS_QUICKNESS = 8

-- How far below its place something heavy is at first, in studs, and how quickly
-- something light and something heavy come up
const HEAVE = 0.6
const UP_QUICK, UP_SLOW = 20, 6

export type Sway = typeof(setmetatable(
	{} :: {
		Share: number, -- of what the heaviest thing does, from LEAST to 1
		Behind: number, -- radians that the thing is turned from its place
		Speed: number, -- of the thing itself, in radians a second
		Walked: number, -- studs
		Stride: number, -- how deep the steps are now, from 0 to 1
		Below: number, -- what is left of the way up, from 1 to 0
	},
	Module
))

function Module.new(mass: number): Sway
	return setmetatable({
		Share = LEAST + (1 - LEAST) * math.clamp(mass / HEAVIEST, 0, 1),
		Behind = 0,
		Speed = 0,
		Walked = 0,
		Stride = 0,
		Below = 1,
	}, Module)
end

--[[
	Goes on by dt seconds, in which the body turned by so many radians to the left and
	went at so many studs a second.
]]
function Module.Update(self: Sway, dt: number, turned: number, speed: number)
	local share, short = self.Share, math.min(dt, LONGEST)
	local quickness = QUICK + (SLOW - QUICK) * share
	local limit = FURTHEST * share
	local behind = math.clamp(self.Behind - turned, -limit, limit)
	self.Speed -= (quickness ^ 2 * behind + 2 * REST * quickness * self.Speed) * short
	self.Behind = math.clamp(behind + self.Speed * short, -limit, limit)

	self.Walked += speed * dt
	local stride = math.min(speed / WALK, 1)
	self.Stride += (stride - self.Stride) * (1 - math.exp(-STEPS_QUICKNESS * dt))
	self.Below *= math.exp(-(UP_QUICK + (UP_SLOW - UP_QUICK) * share) * dt)
end

--[[
	How many studs the thing is below its place now, and how many radians it is turned to
	the left around the body.
]]
function Module.At(self: Sway): (number, number)
	local step = (1 - math.cos(2 * math.pi * self.Walked / STEP)) / 2
	return self.Share * (DIP * self.Stride * step + HEAVE * self.Below), self.Behind
end

return Module
