--!strict

--[[
	Where the mark of a far place stands on the screen. One that you don't see
	from here waits at the edge that you have to turn to.
]]
local Module = {}

-- Pixels from the middle of a mark's point to each edge. At the top are the
-- bars and buttons, and the mark itself stands above its point.
const SIDE, TOP, BOTTOM = 40, 110, 30
-- How far down it waits for something you don't see, as a share of the screen
const UNSEEN = 0.45

--[[
	point is what Camera:WorldToViewportPoint gives, with the depth in Z. isRight
	says whether the place is to the right of where the camera looks.
]]
function Module.place(point: Vector3, isRight: boolean, view: Vector2): Vector2
	-- One close beside you would jump up or down the edge as you pass it.
	if point.Z <= 0 or point.X < 0 or point.X > view.X then
		return Vector2.new(if isRight then view.X - SIDE else SIDE, view.Y * UNSEEN)
	end
	return Vector2.new(
		math.clamp(point.X, SIDE, math.max(view.X - SIDE, SIDE)),
		math.clamp(point.Y, TOP, math.max(view.Y - BOTTOM, TOP))
	)
end

return Module
