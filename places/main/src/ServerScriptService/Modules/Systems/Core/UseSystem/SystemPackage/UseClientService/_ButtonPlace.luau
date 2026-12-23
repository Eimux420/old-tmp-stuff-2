--!strict

--[[
	Where on the screen the button goes: to its thing, but never off the screen
	and never on what stands at the edges.
]]
local Module = {}

-- What is not free for it, in pixels.
export type Free = {
	-- The size of the whole screen.
	View: Vector2,
	-- To every side of the screen.
	Edge: number,
	-- How high Roblox's own bar is.
	Top: number,
	Bottom: number,
	-- From the right edge and from the bar, for what stands in that corner.
	Corner: Vector2,
}

-- On a screen without room for it the button goes in the middle.
local function keepInside(at: number, low: number, high: number): number
	local middle = (low + high) / 2
	return math.clamp(at, math.min(low, middle), math.max(high, middle))
end

--[[
	The middle of a button of this size for a thing that is at this point.
]]
function Module.find(at: Vector2, size: Vector2, free: Free): Vector2
	local half = size / 2
	local x = keepInside(at.X, half.X + free.Edge, free.View.X - half.X - free.Edge)
	local isInCorner = x + half.X > free.View.X - free.Corner.X
	local top = free.Top + (if isInCorner then free.Corner.Y else free.Edge)
	return Vector2.new(x, keepInside(at.Y, top + half.Y, free.View.Y - half.Y - free.Bottom))
end

--[[
	Whether something of this size at this point lies in the bottom right corner
	of the screen.
]]
function Module.isInCorner(at: Vector2, size: Vector2, view: Vector2, corner: Vector2): boolean
	local side = at + size / 2
	return side.X > view.X - corner.X and side.Y > view.Y - corner.Y
end

return Module
