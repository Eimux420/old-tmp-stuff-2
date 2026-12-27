--!strict

-- Seconds a player can stand before a run that was switched on is over. It is
-- enough to press the button first and to turn round without losing it.
const REST = 1

--[[
	Whether a player wants to run. A key is held. A button and a stick's press
	switch it on instead, because a thumb can't hold them and steer, and then
	it ends when the player stands still.
]]
local Module = {}
Module.__index = Module

export type RunSwitch = typeof(setmetatable(
	{} :: {
		IsHeld: boolean,
		IsOn: boolean,
		-- Seconds that the player has been standing
		Rested: number,
	},
	Module
))

function Module.new(): RunSwitch
	return setmetatable({ IsHeld = false, IsOn = false, Rested = 0 }, Module)
end

--[[
	The key went down or up.
]]
function Module.Hold(self: RunSwitch, isHeld: boolean)
	self.IsHeld = isHeld
end

--[[
	The button or the stick was pressed.
]]
function Module.Press(self: RunSwitch)
	self.IsOn = not self.IsOn
	self.Rested = 0
end

--[[
	Moves time on by dt seconds. Whoever can't run now, such as a player who
	takes a heavy part, has to switch it on again.
]]
function Module.Update(self: RunSwitch, dt: number, isMoving: boolean, canRun: boolean)
	self.Rested = if isMoving then 0 else self.Rested + dt
	if not canRun or self.Rested >= REST then
		self.IsOn = false
	end
end

function Module.IsWanted(self: RunSwitch): boolean
	return self.IsHeld or self.IsOn
end

return Module
