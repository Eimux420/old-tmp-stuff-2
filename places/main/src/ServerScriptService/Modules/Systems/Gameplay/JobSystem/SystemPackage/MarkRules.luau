--!strict

const JobSharedService = require("./JobSharedService")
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
const UNSEEN, UNSEEN_IN_SEAT = 0.65, 0.45

--[[
	Whether a place is beside the screen or behind the camera, so its mark waits at
	an edge.
]]
function Module.isUnseen(point: Vector3, view: Vector2): boolean
	return point.Z <= 0 or point.X < 0 or point.X > view.X
end

--[[
	point is what Camera:WorldToViewportPoint gives, with the depth in Z. isRight
	says whether the place is to the right of where the camera looks.
]]
function Module.place(
	point: Vector3,
	isRight: boolean,
	view: Vector2,
	state: StateRules.State
): Vector2
	-- One close beside you would jump up or down the edge as you pass it.
	if Module.isUnseen(point, view) then
		local down = if state == "Sitting" then UNSEEN_IN_SEAT else UNSEEN
		return Vector2.new(if isRight then view.X - SIDE else SIDE, view.Y * down)
	end
	return Vector2.new(
		math.clamp(point.X, SIDE, math.max(view.X - SIDE, SIDE)),
		math.clamp(point.Y, TOP, math.max(view.Y - BOTTOM, TOP))
	)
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
