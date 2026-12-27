--!strict

--[[
	How a player's hand reaches out for what they use, seen from their eyes: up from
	below the picture, to the thing and back again.
]]
local Module = {}

-- Seconds on the way there, on the thing, and on the way back
const OUT, STAY, BACK = 0.1, 0.06, 0.18
-- How near and how far from the eyes the palm goes, in studs. Most things are further
-- away than an arm, and the hand goes their way.
const NEAREST, FURTHEST = 0.9, 1.8
-- From the palm to the tips of the fingers
const FINGERS = 0.42

-- Where the hand comes from: at the right under the picture
Module.Rest = Vector3.new(0.9, -1.6, -0.7)

--[[
	Where the hand goes for a place in the world, seen from the eyes.
]]
function Module.goalOf(eyes: CFrame, place: Vector3): Vector3
	local way = eyes:PointToObjectSpace(place)
	return way.Unit * math.clamp(way.Magnitude - FINGERS, NEAREST, FURTHEST)
end

--[[
	Where the hand is so many seconds after it left from start, or nil once it is back.
]]
function Module.at(seconds: number, start: Vector3, goal: Vector3): Vector3?
	if seconds < OUT then
		-- Quick at first, and slower at the thing
		return goal:Lerp(start, (1 - seconds / OUT) ^ 2)
	elseif seconds < OUT + STAY then
		return goal
	elseif seconds < OUT + STAY + BACK then
		return goal:Lerp(Module.Rest, ((seconds - OUT - STAY) / BACK) ^ 2)
	end
	return nil
end

return Module
