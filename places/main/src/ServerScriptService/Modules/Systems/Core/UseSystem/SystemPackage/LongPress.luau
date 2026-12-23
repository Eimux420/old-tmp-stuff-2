--!strict

--[[
	A press that counts only once it has lasted for a while, on one and the same
	thing. When the player lets go, or the button goes to something else, it is
	over, and only the next press starts again.
]]
local Module = {}
Module.__index = Module

export type LongPress = typeof(setmetatable(
	{} :: {
		-- What the button was on when it went down, or nil while nothing is held
		Key: string?,
		-- In seconds
		Needed: number,
		Lasted: number,
	},
	Module
))

function Module.new(): LongPress
	return setmetatable({ Key = nil :: string?, Needed = 0, Lasted = 0 }, Module)
end

--[[
	The button went down on the use with this key, and has to stay down for this
	many seconds.
]]
function Module.Begin(self: LongPress, key: string, seconds: number)
	self.Key = key
	self.Needed = seconds
	self.Lasted = 0
end

--[[
	The button came up. Answers whether that was too early.
]]
function Module.LetGo(self: LongPress): boolean
	local wasHeld = self.Key ~= nil
	self.Key = nil
	return wasHeld
end

--[[
	Moves time on by dt seconds. key is what the button is on now. Answers true
	once, when it has been held for long enough.
]]
function Module.Update(self: LongPress, dt: number, key: string?): boolean
	if self.Key == nil then
		return false
	elseif key ~= self.Key then
		self.Key = nil
		return false
	end
	self.Lasted += dt
	if self.Lasted < self.Needed then
		return false
	end
	self.Key = nil
	return true
end

function Module.IsOn(self: LongPress, key: string): boolean
	return self.Key == key
end

--[[
	How much of the time is over, from 0 to 1.
]]
function Module.Filled(self: LongPress): number
	return if self.Key then math.min(self.Lasted / self.Needed, 1) else 0
end

--[[
	A time in words, such as "3 seconds".
]]
function Module.words(seconds: number): string
	return if seconds == 1 then "1 second" else `{seconds} seconds`
end

return Module
