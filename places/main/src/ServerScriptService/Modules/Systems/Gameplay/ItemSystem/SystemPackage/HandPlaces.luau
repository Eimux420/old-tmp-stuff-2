--!strict

--[[
	Finds out from a thing itself where two hands hold it, and where it has to be for
	the arms to reach it and the eyes to look over it. So a new part needs no numbers.
	Every place here is seen from the middle of the body that holds the thing, and that
	body looks along -Z.
]]
local Module = {}

export type Side = "Left" | "Right"

export type Reach = {
	Place: Vector3, -- of the middle of the hand
	Shoulder: Vector3,
	Length: number, -- of the arm, up to the middle of the hand
}

-- How far apart the hands go at most, from the middle of the body. A thing that is
-- wider is held from below.
const WIDEST = 1.35
const BELOW = 0.8
-- With its lower edge under this, the arms don't get below a wide thing. Then the hands
-- lie flat on the side of it that looks to the body, this high and this far apart.
const LOWEST_EDGE = -0.8
const FLAT_HEIGHT, FLAT_ASIDE = -0.35, 0.85
-- How high on its side a thing is held, and how much nearer than its middle, as a
-- share of half its size
const HIGH, NEAR = 0.35, 0.3
-- How far the palms turn up at a side and below, and the fingers outwards on a flat
-- side, in radians
const TURNED, TURNED_UP, SPREAD = math.rad(25), math.rad(90), math.rad(20)
-- Studs that a ray starts outside the thing
const OUTSIDE = 1
-- An arm that holds something is never quite straight.
const BENT = 0.94

-- How far under the middle of the picture the top of a thing is, in first person
const UNDER = math.rad(20)
-- Steeper than this it goes no further, or it would jump over the head.
const STEEPEST = math.rad(70)
-- The most a thing goes down and up for that, in studs
const LOWEST, HIGHEST = -1, 1.5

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

-- Where a ray from this place meets the thing, or where the box around it ends.
local function touch(
	thing: Model,
	body: CFrame,
	from: Vector3,
	way: Vector3,
	edge: Vector3
): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { thing }
	local hit =
		workspace:Raycast(body:PointToWorldSpace(from), body:VectorToWorldSpace(way), params)
	return if hit then body:PointToObjectSpace(hit.Position) else edge
end

--[[
	Where the hand of one side goes, and how it is turned, with its palm against the
	thing. hand is the size of that hand.
]]
function Module.find(thing: Model, body: CFrame, hand: Vector3, side: Side): CFrame
	local out = if side == "Right" then 1 else -1
	local middle, half = Module.boxOf(thing, body)
	local depth, bottom = middle.Z + half.Z * NEAR, middle.Y - half.Y
	local flank = middle.X + out * half.X

	if math.abs(flank) <= WIDEST then
		-- From the side, with the fingers forwards
		local edge = Vector3.new(flank, middle.Y + half.Y * HIGH, depth)
		local from = edge + Vector3.new(out * OUTSIDE, 0, 0)
		local way = Vector3.new(-out * (OUTSIDE + 2 * half.X), 0, 0)
		return CFrame.new(touch(thing, body, from, way, edge) + Vector3.new(out * hand.X / 2, 0, 0))
			* CFrame.Angles(math.pi / 2, 0, 0)
			* CFrame.Angles(0, -out * TURNED, 0)
	end

	if bottom >= LOWEST_EDGE then
		-- From below, with the fingers forwards and the palms up
		local edge = Vector3.new(out * BELOW, bottom, depth)
		local from = edge - Vector3.new(0, OUTSIDE, 0)
		local way = Vector3.new(0, OUTSIDE + 2 * half.Y, 0)
		return CFrame.new(touch(thing, body, from, way, edge) - Vector3.new(0, hand.X / 2, 0))
			* CFrame.Angles(math.pi / 2, 0, 0)
			* CFrame.Angles(0, -out * TURNED_UP, 0)
	end

	-- Flat on the side that looks to the body, with the fingers up
	local height = math.clamp(FLAT_HEIGHT, bottom, middle.Y + half.Y)
	local edge = Vector3.new(out * FLAT_ASIDE, height, middle.Z + half.Z)
	local from = edge + Vector3.new(0, 0, OUTSIDE)
	local way = Vector3.new(0, 0, -OUTSIDE - 2 * half.Z)
	local fingersUp = CFrame.fromMatrix(
		Vector3.zero,
		Vector3.new(0, 0, out),
		-Vector3.yAxis,
		Vector3.new(out, 0, 0)
	)
	return CFrame.new(touch(thing, body, from, way, edge) + Vector3.new(0, 0, hand.X / 2))
		* CFrame.Angles(0, 0, -out * SPREAD)
		* fingersUp
end

--[[
	How far a thing has to move for an arm to reach its place on it, when it should be
	raised this much. It comes nearer first, as far as there is room before the body,
	and then up.
]]
function Module.comeCloser(reach: Reach, raised: number, room: number): Vector3
	local way = reach.Place + Vector3.new(0, raised, 0) - reach.Shoulder
	local length = reach.Length * BENT
	local far = math.sqrt(math.max(0, length ^ 2 - way.X ^ 2 - way.Y ^ 2))
	local nearer = math.clamp(-way.Z - far, 0, math.max(0, room))
	local down = math.sqrt(math.max(0, length ^ 2 - way.X ^ 2 - (way.Z + nearer) ^ 2))
	return Vector3.new(0, raised + math.max(0, -way.Y - down), nearer)
end

--[[
	How many studs higher a thing has to be for its top to stay at the lower edge of
	the picture in first person. eye is how high the eyes are, and pitch how far they
	look up, in radians. middle and half are of boxOf.
]]
function Module.lift(middle: Vector3, half: Vector3, eye: number, pitch: number): number
	local angle = math.clamp(pitch - UNDER, -STEEPEST, STEEPEST)
	local top = eye - middle.Z * math.tan(angle)
	return math.clamp(top - (middle.Y + half.Y), LOWEST, HIGHEST)
end

return Module
