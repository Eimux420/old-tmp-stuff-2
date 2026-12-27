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
	-- Beside one of them, or in the corner between two
	local across, down = { at.X }, { at.Y }
	for _, other in taken do
		table.insert(across, other.Min.X - half.X)
		table.insert(across, other.Max.X + half.X)
		table.insert(down, other.Min.Y - half.Y)
		table.insert(down, other.Max.Y + half.Y)
	end
	local best: Vector2? = nil
	local least = math.huge
	for _, x in across do
		for _, y in down do
			local try = Vector2.new(x, y)
			local distance = (try - at).Magnitude
			if distance >= least then
				continue
			end
			local place = Rect.new(try - half, try + half)
			if Module.isInside(place, room) and Module.isFree(place, taken) then
				best, least = try, distance
			end
		end
	end
	return best or at
end

return Module
