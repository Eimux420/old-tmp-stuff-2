--!strict

const JobSharedService = require("./JobSharedService")
const KeepClear = require("@game/ServerScriptService/Modules/Shared/Look/KeepClear")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

--[[
	Where the mark of a far place stands on the screen, and for how long. One that
	you don't see from here waits at the edge that you have to turn to.
]]
local Module = {}

-- Pixels from the middle of a mark's point to each edge. At the top are the
-- bars and buttons, and the mark itself stands above its point.
const SIDE, TOP, BOTTOM = 40, 110, 30
-- How far down it waits for something you don't see, as a share of the screen. On
-- foot that is between a phone's buttons at the top right and the one to jump. In a
-- seat those at the top are gone, and the pedals reach higher.
const UNSEEN, UNSEEN_IN_SEAT = 0.65, 0.5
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

export type Look = {
	View: Vector2,
	State: StateRules.State,
	-- How large the mark is, with its point at the bottom
	Size: Vector2,
	-- The gauges and buttons that it must not lie on
	Taken: { Rect },
}

-- What a mark would lie on makes it go to one side. In a seat it never goes down for
-- that, or it would end up on the pedals, which are not among what is taken.
local function keepClear(at: Vector2, waitsAt: number, look: Look): Vector2
	-- KeepClear counts from the middle.
	local up = Vector2.new(0, look.Size.Y / 2)
	local side = SIDE - look.Size.X / 2
	local lowest = if look.State == "Sitting" then waitsAt else look.View.Y - BOTTOM
	local room = Rect.new(side, TOP - look.Size.Y, look.View.X - side, math.max(at.Y, lowest))
	local free = KeepClear.find(at - up, look.Size, look.Taken, room) + up
	return if (free - at).Magnitude > FARTHEST * look.View.X then at else free
end

--[[
	Where the mark's point goes. point is what Camera:WorldToViewportPoint gives, with
	the depth in Z. isRight says whether the place is to the right of where the camera
	looks.
]]
function Module.place(point: Vector3, isRight: boolean, look: Look): Vector2
	local view = look.View
	local waitsAt = view.Y * (if look.State == "Sitting" then UNSEEN_IN_SEAT else UNSEEN)
	-- One close beside you would jump up or down the edge as you pass it.
	local at = if Module.isUnseen(point, view)
		then Vector2.new(if isRight then view.X - SIDE else SIDE, waitsAt)
		else Vector2.new(
			math.clamp(point.X, SIDE, math.max(view.X - SIDE, SIDE)),
			math.clamp(point.Y, TOP, math.max(view.Y - BOTTOM, TOP))
		)
	return keepClear(at, waitsAt, look)
end

--[[
	What a mailbox shows to somebody this many studs away: the button to post, or
	else its mark. The button only works for what is ahead of the camera. In a seat
	a note says that they have to get out.
]]
function Module.shows(
	studs: number,
	isAhead: boolean,
	state: StateRules.State
): "Button" | "Mark" | "GetOut"
	if studs > JobSharedService.Reach then
		return "Mark"
	elseif state == "Sitting" then
		return "GetOut"
	end
	return if isAhead and StateRules.allows(state, true) then "Button" else "Mark"
end

return Module
