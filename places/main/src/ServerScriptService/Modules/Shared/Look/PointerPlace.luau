--!strict

const KeepClear = require("./KeepClear")

--[[
	Where the tape of a pointer lies: beside the thing that it points at, with room for
	the arrow between them.
]]
local Module = {}

export type Side = "Left" | "Right" | "Below" | "Above"

export type Look = {
	-- What it points at. All of these are places on the screen, in pixels.
	Thing: Rect,
	-- How large the tape is
	Size: Vector2,
	-- How long the arrow is
	Arrow: number,
	-- Where the tape may lie at all
	Room: Rect,
	-- What it must not lie on
	Taken: { Rect },
	-- Where it lies now. It stays there as long as it can, or it would jump about.
	Side: Side?,
}

export type Place = {
	Side: Side,
	-- The middle of the tape
	Middle: Vector2,
	-- The two ends of the arrow
	From: Vector2,
	To: Vector2,
}

-- From the best side to the last
const SIDES: { Side } = { "Left", "Right", "Below", "Above" }
-- Where the tape is, seen from the thing
const WAYS: { [Side]: Vector2 } = {
	Left = Vector2.new(-1, 0),
	Right = Vector2.new(1, 0),
	Below = Vector2.new(0, 1),
	Above = Vector2.new(0, -1),
}
-- How the tape lies along that side of the thing: in its middle, or even with one of its
-- ends when something else is in the way there
const LAYS = { 0, 1, -1 }
-- The arrow never starts at a corner of the tape, but this part of its size away.
const FROM_CORNER = 0.2

local function clampTo(point: Vector2, least: Vector2, most: Vector2): Vector2
	return point:Min(most):Max(least)
end

local function placeAt(side: Side, lay: number, look: Look): Place
	local way = WAYS[side]
	-- 1 for the axis along that side of the thing, and 0 for the other one
	local along = Vector2.new(math.abs(way.Y), math.abs(way.X))
	local thing, half = look.Thing, look.Size / 2
	local middle = (thing.Min + thing.Max) / 2
	local edge = middle + way * (thing.Max - thing.Min) / 2
	local tape = edge + way * (Vector2.one * look.Arrow + half)
	tape += (half - (thing.Max - thing.Min) / 2) * lay * along
	-- It gives way along the thing, and never comes nearer or goes farther.
	local inRoom = clampTo(tape, look.Room.Min + half, look.Room.Max - half)
	tape += (inRoom - tape) * along
	local reach = half * (1 - 2 * FROM_CORNER) * along
	return {
		Side = side,
		Middle = tape,
		From = clampTo(middle, tape - reach, tape + reach) * along
			+ (tape - way * half) * (Vector2.one - along),
		To = edge,
	}
end

local function isFree(place: Place, look: Look): boolean
	local half = look.Size / 2
	local tape = Rect.new(place.Middle - half, place.Middle + half)
	return KeepClear.isInside(tape, look.Room) and KeepClear.isFree(tape, look.Taken)
end

local function firstFree(sides: { Side }, look: Look): Place?
	for _, lay in LAYS do
		for _, side: Side in sides do
			local place = placeAt(side, lay, look)
			if isFree(place, look) then
				return place
			end
		end
	end
	return nil
end

--[[
	The best free place, or nil when there is none.
]]
function Module.find(look: Look): Place?
	local same = if look.Side then firstFree({ look.Side }, look) else nil
	return same or firstFree(SIDES, look)
end

return Module
