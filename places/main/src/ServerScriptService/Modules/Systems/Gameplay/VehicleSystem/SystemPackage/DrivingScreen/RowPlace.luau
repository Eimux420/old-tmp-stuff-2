--!strict

--[[
	Where the row of buttons at the top of a seat's screen is, and where a button of
	another system has room beside it. All of it is in units from the top right corner.
]]
local Module = {}

Module.Right, Module.Top, Module.Gap = 16, 4, 4

--[[
	The top right corner of the free place next to a row of this size. It is under the
	row. On a phone the handbrake is close below, so there it is at the row's left. While
	the engine is being started, the start helper's strips stand there and the handbrake
	isn't on the screen yet.
]]
function Module.nextTo(row: Vector2, isPhone: boolean, isStarting: boolean): Vector2
	if isPhone and not isStarting then
		return Vector2.new(Module.Right + row.X + Module.Gap, Module.Top)
	end
	return Vector2.new(Module.Right, Module.Top + row.Y + Module.Gap)
end

return Module
