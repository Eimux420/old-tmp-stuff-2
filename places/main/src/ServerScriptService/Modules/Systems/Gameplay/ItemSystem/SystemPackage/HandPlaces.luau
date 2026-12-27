--!strict

--[[
	Finds out from a thing itself where two hands hold it, and how high it is for
	whoever looks over it. So a new part needs no numbers for that.
]]
local Module = {}

export type Side = "Left" | "Right"

-- How far apart the hands go at most, from the middle of the body. A thing that is
-- wider is held from below.
const WIDEST = 1.35
const BELOW = 0.8
-- How high on its side a thing is held, and how much nearer than its middle, as a
-- share of half its size
const HIGH, NEAR = 0.35, 0.3
-- How far the palms turn up, in degrees, at a side and below
const TURNED, TURNED_UP = 25, 90
-- Studs that a ray starts outside the thing
const OUTSIDE = 1

-- How far under the middle of the picture the top of a thing is, in first person
const UNDER = math.rad(20)
-- Steeper than this it goes no further, or it would jump over the head.
const STEEPEST = math.rad(70)
-- The most a thing goes down and up for that, in studs. Further down the arms don't
-- reach it.
const LOWEST, HIGHEST = -0.5, 1.5

--[[
	The middle of the box around a thing, and half the size of it, both along the
	axes of the body that holds it.
]]
function Module.boxOf(thing: Model, body: CFrame): (Vector3, Vector3)
	local box, size = thing:GetBoundingBox()
	local half = Vector3.zero
	for _, edge in { box.RightVector * size.X, box.UpVector * size.Y, box.LookVector * size.Z } do
		half += body:VectorToObjectSpace(edge / 2):Abs()
	end
	return body:PointToObjectSpace(box.Position), half
end

local function cast(thing: Model, body: CFrame, from: Vector3, way: Vector3): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { thing }
	local hit =
		workspace:Raycast(body:PointToWorldSpace(from), body:VectorToWorldSpace(way), params)
	return if hit then body:PointToObjectSpace(hit.Position) else nil
end

--[[
	Where the hand of one side goes, in the world. The arm comes from the body with
	its fingers forwards, and its palm lies against the thing. hand is the size of
	that hand.
]]
function Module.find(thing: Model, body: CFrame, hand: Vector3, side: Side): CFrame
	local out = if side == "Right" then 1 else -1
	local middle, half = Module.boxOf(thing, body)
	local depth = middle.Z + half.Z * NEAR
	local edge = middle.X + out * half.X

	if math.abs(edge) <= WIDEST then
		local height = middle.Y + half.Y * HIGH
		local from = Vector3.new(edge + out * OUTSIDE, height, depth)
		local way = Vector3.new(-out * (OUTSIDE + 2 * half.X), 0, 0)
		local at = cast(thing, body, from, way) or Vector3.new(edge, height, depth)
		return body
			* CFrame.new(at + Vector3.new(out * hand.X / 2, 0, 0))
			* CFrame.Angles(math.pi / 2, 0, 0)
			* CFrame.Angles(0, -out * math.rad(TURNED), 0)
	end

	local from = Vector3.new(out * BELOW, middle.Y - half.Y - OUTSIDE, depth)
	local way = Vector3.new(0, OUTSIDE + 2 * half.Y, 0)
	local at = cast(thing, body, from, way) or Vector3.new(out * BELOW, middle.Y - half.Y, depth)
	return body
		* CFrame.new(at - Vector3.new(0, hand.X / 2, 0))
		* CFrame.Angles(math.pi / 2, 0, 0)
		* CFrame.Angles(0, -out * math.rad(TURNED_UP), 0)
end

--[[
	How many studs higher a thing has to be for its top to stay at the lower edge of
	the picture in first person. eye is how high the eyes are over the middle of the
	body, and pitch how far they look up, in radians. middle and half are of boxOf.
]]
function Module.lift(middle: Vector3, half: Vector3, eye: number, pitch: number): number
	local angle = math.clamp(pitch - UNDER, -STEEPEST, STEEPEST)
	local top = eye - middle.Z * math.tan(angle)
	return math.clamp(top - (middle.Y + half.Y), LOWEST, HIGHEST)
end

return Module
