--!strict

const ItemSharedService = require("./ItemSharedService")

--[[
	Finds out from a thing itself where two hands hold it, and where it has to be for
	the arms to reach it and the eyes to look over it. So a new part needs no numbers.
	Every place here is seen from the middle of the body that holds the thing, and that
	body looks along -Z.
]]
local Module = {}

export type Side = "Left" | "Right"

export type Place = {
	-- On the thing, or in the middle of a bar
	Point: Vector3,
	-- From there into the thing
	Into: Vector3,
	-- At its own side, on the side that looks to the body, around a bar there, or on the
	-- inner side of a thing that hangs beside the body
	On: "Side" | "Front" | "Bar" | "Beside",
}

export type Reach = {
	Hand: Vector3, -- where the middle of the hand goes
	Shoulder: Vector3,
	Length: number, -- of the arm, up to the middle of the hand
}

-- How high on a thing the hands are, as a share of half its size
const HIGH = 0.35

-- A thing that goes no further to the side than this is held at its sides. The hands
-- are this much nearer than its middle, as shares of half its size: at the first of
-- these where its side is no more than INWARDS from the side of its box.
const WIDEST = 1.35
const NEAR, INWARDS = { 0.3, 0, -0.3, 0.6, -0.6 }, 0.25
-- A place one stud further ahead has to be this much further out to be the better one.
const AHEAD_COSTS = 0.3
-- A side that is turned further away than this is only an edge or a hole.
const STRAIGHT = 0.5

-- On a wider one the hands are this far from its middle: the first of these where it
-- has something to hold. What is no thicker than BAR is a bar.
const ASIDE = { 0.8, 1.1, 1.4, 0.5 }
const BAR = 0.35
-- Two spots over each other belong together with no more than this between them.
const FLAT = 0.2

-- A thing whose inner side is further out than this hangs beside the body. One arm
-- holds it this high and this far ahead, and the eyes see a hand further ahead.
const BESIDE = 1.2
const BESIDE_HEIGHT, BESIDE_AHEAD, BESIDE_SEEN = -0.3, -0.4, -1.9

const AHEAD = Vector3.new(0, 0, -1)

-- What feels for the thing: a ball with this radius, so that it finds a thin pipe too,
-- from this far outside. It looks from the bottom to the top in steps of this height.
const BALL, OUTSIDE, STEP = 0.05, 1, 0.1

-- An arm that holds something is never quite straight.
const BENT = 0.94
-- How near the middle of the body a thing may come, and how wide the belly is
const BELLY, BELLY_WIDTH = 0.65, 1.8

-- How far under the middle of the picture a thing begins, in first person
const UNDER = math.rad(20)
-- At how many depths its top is felt for that
const DEPTHS = 7
-- Steeper than this it goes no further, or it would jump over the head.
const STEEPEST = math.rad(70)
-- The most a thing goes down and up for that, in studs
const LOWEST, HIGHEST = -1, 1.5

local function only(thing: Model): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { thing }
	return params
end

local function isBeside(middle: Vector3, half: Vector3): boolean
	return math.abs(middle.X) - half.X > BESIDE
end

--[[
	The middle of the box around a thing, and half the size of it along the axes of the
	body.
]]
function Module.boxOf(thing: Model, body: CFrame): (Vector3, Vector3)
	local box, size = thing:GetBoundingBox()
	local half = Vector3.zero
	for _, edge in { box.RightVector * size.X, box.UpVector * size.Y, box.LookVector * size.Z } do
		half += body:VectorToObjectSpace(edge / 2):Abs()
	end
	return body:PointToObjectSpace(box.Position), half
end

-- Where the thing itself says that the right hand goes, from the middle of its box
local function saidBy(thing: Model): Vector3?
	local said = thing:GetAttribute(ItemSharedService.HandsAt)
	return if typeof(said) == "Vector3" then said else nil
end

--[[
	How many studs a thing can come nearer to the belly. What reaches past the sides of
	the body doesn't count.
]]
function Module.roomBefore(thing: Model, body: CFrame): number
	local middle, half = Module.boxOf(thing, body)
	local said = saidBy(thing)
	if said then
		return math.max(0, -(middle.Z + said.Z) - BELLY)
	end
	local belt = Vector3.new(BELLY_WIDTH, half.Y * 2, 0.05)
	-- From behind the body, as a cast doesn't see what it starts in
	local from = body * CFrame.new(0, middle.Y, OUTSIDE)
	local way = body.LookVector * (half.Z - middle.Z + OUTSIDE)
	local hit = workspace:Blockcast(from, belt, way, only(thing))
	local near = if hit then hit.Distance - OUTSIDE else -(middle.Z + half.Z)
	return math.max(0, near - BELLY)
end

-- How near the thing comes at this place along the body's X: the Z of it for each step
-- from its bottom up, where there is anything
local function feel(thing: Model, body: CFrame, x: number): { [number]: number }
	local middle, half = Module.boxOf(thing, body)
	local start = middle.Z + half.Z + OUTSIDE
	local way = body.LookVector * (OUTSIDE + 2 * half.Z)
	local params = only(thing)
	local found: { [number]: number } = {}
	for step = 0, math.ceil(2 * half.Y / STEP) do
		local from = Vector3.new(x, middle.Y - half.Y + step * STEP, start)
		local hit = workspace:Spherecast(body:PointToWorldSpace(from), BALL, way, params)
		if hit then
			found[step] = body:PointToObjectSpace(hit.Position).Z
		end
	end
	return found
end

-- What there is to hold at this place along the body's X, as high as the hand should be
-- or as near to that as anything is
local function holdAt(thing: Model, body: CFrame, x: number, height: number): Place?
	local middle, half = Module.boxOf(thing, body)
	local bottom = middle.Y - half.Y
	local found = feel(thing, body, x)
	local best: number? = nil
	for step in found do
		local off = math.abs(bottom + step * STEP - height)
		if best == nil or off < math.abs(bottom + best * STEP - height) then
			best = step
		end
	end
	if best == nil then
		return nil
	end
	local low, high = best, best
	while found[low - 1] and math.abs(found[low - 1] - found[low]) < FLAT do
		low -= 1
	end
	while found[high + 1] and math.abs(found[high + 1] - found[high]) < FLAT do
		high += 1
	end
	local thick = (high - low) * STEP
	if thick <= BAR then
		local z = found[math.round((low + high) / 2)] - thick / 2
		local point = Vector3.new(x, bottom + (low + high) / 2 * STEP, z)
		return { Point = point, Into = AHEAD, On = "Bar" }
	end
	return { Point = Vector3.new(x, bottom + best * STEP, found[best]), Into = AHEAD, On = "Front" }
end

-- The place on the side of a wide thing that looks to the body
local function onNearSide(thing: Model, body: CFrame, out: number): Place
	local middle, half = Module.boxOf(thing, body)
	local height = middle.Y + half.Y * HIGH
	for _, aside in ASIDE do
		local place = holdAt(thing, body, middle.X + out * aside, height)
		if place then
			return place
		end
	end
	local point = Vector3.new(middle.X + out * ASIDE[1], height, middle.Z + half.Z)
	return { Point = point, Into = AHEAD, On = "Front" }
end

-- The place on the side of a thing that both arms reach around
local function atSide(thing: Model, body: CFrame, out: number): Place
	local middle, half = Module.boxOf(thing, body)
	local inwards = Vector3.new(-out, 0, 0)
	local way = body:VectorToWorldSpace(inwards) * (OUTSIDE + 2 * half.X)
	local params = only(thing)
	local best: Place? = nil
	for _, nearer in NEAR do
		local flank = middle + half * Vector3.new(out, HIGH, nearer)
		local from = body:PointToWorldSpace(flank - inwards * OUTSIDE)
		local hit = workspace:Spherecast(from, BALL, way, params)
		if hit then
			local point = body:PointToObjectSpace(hit.Position)
			local more = if best then point - best.Point else nil
			if more == nil or more.X * out + more.Z * AHEAD_COSTS > 0 then
				local into = -body:VectorToObjectSpace(hit.Normal)
				into = if into:Dot(inwards) > STRAIGHT then into else inwards
				best = { Point = point, Into = into, On = "Side" }
			end
			if (flank.X - point.X) * out < INWARDS then
				break
			end
		end
	end
	local flank = middle + half * Vector3.new(out, HIGH, NEAR[1])
	return best or { Point = flank, Into = inwards, On = "Side" }
end

--[[
	Where the hand of one side goes, or nil for the hand that has nothing to hold of a
	thing beside the body. With isSeen it is further ahead there, where the player's own
	eyes see it.
	A thing can say it itself in the attributes HandsAt and HandsOnBar.
]]
function Module.find(thing: Model, body: CFrame, side: Side, isSeen: boolean): Place?
	local out = if side == "Right" then 1 else -1
	local middle, half = Module.boxOf(thing, body)
	local said = saidBy(thing)
	if said then
		return {
			Point = middle + said * Vector3.new(out, 1, 1),
			Into = AHEAD,
			On = if thing:GetAttribute(ItemSharedService.HandsOnBar) then "Bar" else "Front",
		}
	end
	if isBeside(middle, half) then
		if middle.X * out < 0 then
			return nil
		end
		local ahead = if isSeen then BESIDE_SEEN else BESIDE_AHEAD
		return {
			Point = Vector3.new(
				middle.X - out * half.X,
				math.clamp(BESIDE_HEIGHT, middle.Y - half.Y, middle.Y + half.Y),
				math.clamp(ahead, middle.Z - half.Z, middle.Z + half.Z)
			),
			Into = Vector3.new(out, 0, 0),
			On = "Beside",
		}
	end

	if math.abs(middle.X + out * half.X) > WIDEST then
		return onNearSide(thing, body, out)
	end
	return atSide(thing, body, out)
end

--[[
	How a hand is turned that lies on a place with its palm. -Z goes along the fingers,
	which point this way as far as the thing lets them, and +Y to the thumb. The back of
	a right hand is at +X, and that of a left one at -X.
]]
function Module.lay(place: Place, side: Side, fingers: Vector3): CFrame
	local right = if side == "Right" then -place.Into else place.Into
	local back = right * fingers:Dot(right) - fingers
	if back.Magnitude < 0.001 then
		-- They would go straight into it, so any way along it will do.
		back = right:Cross(if math.abs(right.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis)
	end
	back = back.Unit
	return CFrame.fromMatrix(place.Point, right, back:Cross(right), back)
end

--[[
	How far a thing has to move for an arm to reach its place on it. It comes nearer
	first, as far as there is room before the body, and then the short way to the
	shoulder: a little up, and what is behind it goes a little into the belly.
]]
function Module.comeCloser(reach: Reach, room: number): Vector3
	local way = reach.Hand - reach.Shoulder
	local length = reach.Length * BENT
	local far = math.sqrt(math.max(0, length ^ 2 - way.X ^ 2 - way.Y ^ 2))
	local nearer = math.clamp(-way.Z - far, 0, math.max(0, room))
	local rest = Vector3.new(0, way.Y, way.Z + nearer)
	local short = rest.Magnitude - math.sqrt(math.max(0, length ^ 2 - way.X ^ 2))
	-- A Vector3 keeps fewer digits than a number.
	if short < 0.001 then
		return Vector3.new(0, 0, nearer)
	end
	return Vector3.new(0, 0, nearer) - rest.Unit * short
end

--[[
	The top of a thing at some depths: X is how far ahead of the body, and Y how high.
	A thing that hangs beside the body has none, as nobody looks over it.
]]
function Module.topOf(thing: Model, body: CFrame): { Vector2 }
	local middle, half = Module.boxOf(thing, body)
	local tops: { Vector2 } = {}
	if isBeside(middle, half) then
		return tops
	end
	local params = only(thing)
	local deep = 2 * half.Z / DEPTHS
	local over = middle.Y + half.Y + OUTSIDE
	for depth = 1, DEPTHS do
		local z = middle.Z + half.Z - (depth - 0.5) * deep
		local hit = workspace:Blockcast(
			body * CFrame.new(middle.X, over, z),
			Vector3.new(2 * half.X, 0.05, deep),
			-body.UpVector * (OUTSIDE + 2 * half.Y),
			params
		)
		if hit then
			table.insert(tops, Vector2.new(deep / 2 - z, over - hit.Distance))
		end
	end
	return tops
end

--[[
	How many studs higher a thing has to be to begin at the lower edge of the picture in
	first person. eye is how high the eyes are, and pitch how far they look up, in
	radians. tops are of topOf, and the thing is this much nearer than there.
]]
function Module.lift(tops: { Vector2 }, nearer: number, eye: number, pitch: number): number
	if #tops == 0 then
		return 0
	end
	local slope = math.tan(math.clamp(pitch - UNDER, -STEEPEST, STEEPEST))
	local up = HIGHEST
	for _, top in tops do
		up = math.min(up, eye + (top.X - nearer) * slope - top.Y)
	end
	return math.max(up, LOWEST)
end

return Module
