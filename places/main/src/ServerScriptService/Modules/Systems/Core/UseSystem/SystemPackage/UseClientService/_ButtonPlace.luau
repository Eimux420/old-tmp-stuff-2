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
	-- From the bottom right corner, for the buttons under a thumb. None without
	-- touch.
	Thumbs: Vector2,
	-- Whether the strip for putting down is there, in the middle of the lower edge
	HasDrop: boolean?,
	-- What there is to read at the left, from the edge on
	Cards: { Rect },
	-- The page with the goal, at the top
	Goal: Rect?,
}

-- On a screen without room for it the button goes in the middle.
local function keepInside(at: number, low: number, high: number): number
	local middle = (low + high) / 2
	return math.clamp(at, math.min(low, middle), math.max(high, middle))
end

local function touches(at: Vector2, size: Vector2, card: Rect): boolean
	local least, most = at - size / 2, at + size / 2
	return least.X < card.Max.X
		and most.X > card.Min.X
		and least.Y < card.Max.Y
		and most.Y > card.Min.Y
end

-- from is where the room starts at the left.
local function put(at: Vector2, size: Vector2, free: Free, from: number): Vector2
	local half = size / 2
	local left, right = half.X + from + free.Edge, free.View.X - half.X
	local top, bottom = free.Top + free.Edge, free.View.Y - free.Bottom
	local x = keepInside(at.X, left, right - free.Edge)
	local beside, under = right - free.Corner.X, free.Top + free.Corner.Y
	if x > beside then
		if bottom - under >= size.Y then
			top = under
		elseif beside >= left then
			-- A small phone has no room between that corner and the jump button.
			x = beside
		elseif free.View.Y - (if free.HasDrop then free.Edge else 0) - under >= size.Y then
			-- Something wide is open there. Between the thumbs there is room under it. On the
			-- smallest phone the button needs a part of the edge for that.
			top, bottom = under, math.max(free.View.Y - free.Edge, under + size.Y)
			x = keepInside(x, left, right - free.Edge - free.Thumbs.X)
		end
	end
	return Vector2.new(x, keepInside(at.Y, top + half.Y, bottom - half.Y))
end

-- The place right of the card, under the corner and over the thumbs, or nil. Both
-- keep a gap around them, and on a small phone the button needs a part of it.
local function squeeze(at: Vector2, size: Vector2, free: Free, card: Rect): Vector2?
	local half = size / 2
	local left, right = card.Max.X + free.Edge + half.X, free.View.X - free.Edge - half.X
	local top, bottom = free.Top + free.Corner.Y, free.View.Y - free.Bottom
	if left > right or bottom - top + 2 * free.Edge < size.Y then
		return nil
	end
	return Vector2.new(math.clamp(at.X, left, right), (top + bottom) / 2)
end

-- The place right of the card, or nil without room there
local function besideCard(at: Vector2, size: Vector2, free: Free, card: Rect): Vector2?
	local place = put(at, size, free, card.Max.X)
	-- It could end up between the card and the thumbs.
	return if place.X - size.X / 2 >= card.Max.X then place else squeeze(at, size, free, card)
end

--[[
	The middle of a button of this size for a thing that is at this point. It goes
	to the right of a card that it would lie on, if there is room, and under the goal.
]]
function Module.find(at: Vector2, size: Vector2, free: Free): Vector2
	local place = put(at, size, free, 0)
	for _, card in free.Cards do
		if touches(place, size, card) then
			place = besideCard(at, size, free, card) or place
		end
	end
	local goal = free.Goal
	return if goal and touches(place, size, goal)
		then Vector2.new(place.X, goal.Max.Y + size.Y / 2)
		else place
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
