--!strict

const KeepClear = require("./KeepClear")
const ScreenThings = require("./ScreenThings")

--[[
	Where the yellow mark of a place in the world stands on the screen. One for a place
	that you don't see from here waits at the edge that you have to turn to.
]]
local Module = {}

export type Look = {
	-- The size of the whole screen, in pixels
	View: Vector2,
	IsInSeat: boolean,
	-- How large the mark is, with its point at the bottom
	Size: Vector2,
	-- The gauges and buttons that it must not lie on
	Taken: { Rect },
}

-- What a mark keeps off, for ScreenThings
Module.KeptOff = {
	"Needs",
	"Card",
	"UseButton",
	"Goal",
	"Bag",
	"View",
	"Run",
	"Jump",
	"Stick",
	"SeatButtons",
	"Handbrake",
	"Choke",
	"StartHelp",
	"Start",
} :: { ScreenThings.Name }

-- Pixels from the side of a mark to that edge
const SIDE = 20
-- Pixels from its point to the edge. At the top are the bars and buttons, and the mark
-- itself stands above its point.
const TOP, BOTTOM = 110, 30
-- How far down it waits for something you don't see, as a share of the screen. On
-- foot that is between a phone's buttons at the top right and the one to jump. In a
-- seat those at the top are gone, and the pedals reach higher.
const UNSEEN, UNSEEN_IN_SEAT = 0.65, 0.5
-- In a seat no mark goes farther down out of the way. A phone's pedals begin there, and
-- they are not among what is taken.
const LOWEST_IN_SEAT = 0.61
-- A mark never goes farther than this out of the way, as a share of the screen's width.
-- From there it would lead to another place.
const FARTHEST = 0.25

--[[
	Whether a place is beside the screen or behind the camera, so its mark waits at
	an edge.
]]
function Module.isUnseen(point: Vector3, view: Vector2): boolean
	return point.Z <= 0 or point.X < 0 or point.X > view.X
end

-- What a mark would lie on makes it go to one side of that.
local function keepClear(at: Vector2, look: Look): Vector2
	-- KeepClear counts from the middle.
	local up = Vector2.new(0, look.Size.Y / 2)
	local lowest = if look.IsInSeat then look.View.Y * LOWEST_IN_SEAT else look.View.Y - BOTTOM
	local room = Rect.new(SIDE, TOP - look.Size.Y, look.View.X - SIDE, math.max(at.Y, lowest))
	local free = KeepClear.find(at - up, look.Size, look.Taken, room) + up
	return if (free - at).Magnitude > FARTHEST * look.View.X then at else free
end

--[[
	Where the mark's point goes. point is what Camera:WorldToViewportPoint gives, with
	the depth in Z. isRight says whether the place is to the right of where the camera
	looks.
]]
function Module.find(point: Vector3, isRight: boolean, look: Look): Vector2
	local view = look.View
	local left = SIDE + look.Size.X / 2
	local right = math.max(view.X - left, left)
	local waitsAt = view.Y * (if look.IsInSeat then UNSEEN_IN_SEAT else UNSEEN)
	-- One close beside you would jump up or down the edge as you pass it.
	local at = if Module.isUnseen(point, view)
		then Vector2.new(if isRight then right else left, waitsAt)
		else Vector2.new(
			math.clamp(point.X, left, right),
			math.clamp(point.Y, TOP, math.max(view.Y - BOTTOM, TOP))
		)
	return keepClear(at, look)
end

return Module
