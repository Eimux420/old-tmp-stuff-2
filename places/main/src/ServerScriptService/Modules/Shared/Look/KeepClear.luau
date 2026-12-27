--!strict

--[[
	Where something goes that must not lie on other things on the screen: right beside
	the one in its way, and no farther than it has to.
]]
local Module = {}

local function touches(place: Rect, other: Rect): boolean
	return place.Min.X < other.Max.X
		and place.Max.X > other.Min.X
		and place.Min.Y < other.Max.Y
		and place.Max.Y > other.Min.Y
end

--[[
	Whether all of a place is in this room.
]]
function Module.isInside(place: Rect, room: Rect): boolean
	return place.Min.X >= room.Min.X
		and place.Max.X <= room.Max.X
		and place.Min.Y >= room.Min.Y
		and place.Max.Y <= room.Max.Y
end

--[[
	Whether a place touches none of these.
]]
function Module.isFree(place: Rect, taken: { Rect }): boolean
	for _, other in taken do
		if touches(place, other) then
			return false
		end
	end
	return true
end

--[[
	The middle of something of this size that wants to be at this point. It stays there
	when that place is free, and also when nothing else in the room is.
]]
function Module.find(at: Vector2, size: Vector2, taken: { Rect }, room: Rect): Vector2
	local half = size / 2
	if Module.isFree(Rect.new(at - half, at + half), taken) then
		return at
	end
	local best: Vector2? = nil
	local least = math.huge
	for _, other in taken do
		for _, try in
			{
				Vector2.new(at.X, other.Min.Y - half.Y),
				Vector2.new(at.X, other.Max.Y + half.Y),
				Vector2.new(other.Min.X - half.X, at.Y),
				Vector2.new(other.Max.X + half.X, at.Y),
			}
		do
			local place = Rect.new(try - half, try + half)
			local distance = (try - at).Magnitude
			if
				distance < least
				and Module.isInside(place, room)
				and Module.isFree(place, taken)
			then
				best, least = try, distance
			end
		end
	end
	return best or at
end

return Module
