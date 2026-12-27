--!strict

--[[
	The way of a driver's right hand from the steering wheel to something beside it, such as
	the key, and back. The gloves that the driver sees and the arms that everybody else sees
	both go by it. All places are from the car's block.
]]
local Module = {}
Module.__index = Module

-- From the wheel to a thing beside it, from there to the next one, or back
const SECONDS = 0.16

--[[
	Something beside the wheel that the hand can hold.
]]
export type Thing = {
	-- What moves it, on the car's block. Its +Z is the way to the driver.
	Motor: Motor6D,
	-- How many studs that way the fingers are
	Out: number,
	-- How far the hand is rolled to the left from its thumb up, in radians
	Roll: number,
}

export type HandWay = typeof(setmetatable(
	{} :: {
		-- What the hand holds or goes to, or nil for the wheel
		Thing: Thing?,
		-- Where it is, and where it left so many seconds ago
		_At: CFrame,
		_From: CFrame,
		_Since: number,
	},
	Module
))

-- The way of a hand that is on the wheel
function Module.new(): HandWay
	return setmetatable({
		Thing = nil,
		_At = CFrame.identity,
		_From = CFrame.identity,
		_Since = SECONDS,
	}, Module)
end

--[[
	Where a hand is that is on this thing, so many studs further out than its fingers.
]]
function Module.placeOf(thing: Thing, further: number): Vector3
	local out = thing.Motor.Transform.Position + (thing.Out + further) * Vector3.zAxis
	return thing.Motor.C0 * out
end

--[[
	Sends the hand to this thing, or back to the wheel with nil.
]]
function Module.Reach(self: HandWay, thing: Thing?)
	if self.Thing ~= thing then
		self.Thing = thing
		self._From, self._Since = self._At, 0
	end
end

--[[
	Goes on for so many seconds, and gives where the hand is then. to is where it has to be
	in the end, which can move.
]]
function Module.Go(self: HandWay, to: CFrame, dt: number): CFrame
	self._Since += dt
	-- Quick at first, and slower at the end
	local left = math.max(1 - self._Since / SECONDS, 0) ^ 2
	self._At = to:Lerp(self._From, left)
	return self._At
end

function Module.IsOnWheel(self: HandWay): boolean
	return self.Thing == nil and self._Since >= SECONDS
end

return Module
