--!strict

--[[
	What the driver's right hand is on while they start the engine: where they did
	something last, and the steering wheel a moment after it.
]]
local Module = {}

-- How long the hand stays on a thing that nothing moves any more, in seconds. With less it
-- would go back to the wheel between two presses of the choke's key.
const STAY = 0.45
-- A choke that goes this far at once was moved by the driver, out of 100. The choke helper
-- pushes it in by 1 at a time.
const LEAST_PULL = 3
const LONG_AGO = -math.huge

-- The names of the motors
export type Name = "key" | "choke_knob"

--[[
	When the driver did last what they need this hand for, by os.clock.
]]
export type Doing = {
	ChokeMoved: number,
	KeyTaken: number,
	KeyHeld: number,
}

function Module.newDoing(): Doing
	return { ChokeMoved = LONG_AGO, KeyTaken = LONG_AGO, KeyHeld = LONG_AGO }
end

--[[
	Whether the driver moved a choke that was here and is there now. For the devices of
	everybody else, which see no more of it.
]]
function Module.isPull(before: number, after: number): boolean
	return math.abs(after - before) >= LEAST_PULL
end

--[[
	What the hand is on now, or nil for the steering wheel.
]]
function Module.thingAt(doing: Doing, now: number): Name?
	local isOnKnob = now - doing.ChokeMoved < STAY
	local isOnKey = now - doing.KeyHeld < STAY
	if isOnKey and not (isOnKnob and doing.ChokeMoved > doing.KeyTaken) then
		return "key"
	end
	return if isOnKnob then "choke_knob" else nil
end

return Module
