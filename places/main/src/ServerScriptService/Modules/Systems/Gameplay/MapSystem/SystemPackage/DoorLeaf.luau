--!strict

--[[
	A leaf is the part of a door that turns. The server and the players' devices
	turn it with the same rules, from what stands in its attributes: where it is
	while it is shut, where its hinge is, and how far it should be open.
]]
local Module = {}

Module.Tag = "DoorLeaf"
-- How far a leaf should be open, in degrees. 0 is shut.
Module.GoalAttribute = "DoorGoal"
-- Seconds that a leaf takes to open or to shut
Module.SwingTime = 0.6

const SHUT_AT, HINGE = "DoorShutAt", "DoorHinge"
-- A little more than a quarter turn, so the leaf is out of the way.
const OPEN = 95
-- Studs before and behind a shut leaf that have to be free, or it would shut
-- on somebody.
const ROOM = 1

local function shutAt(leaf: BasePart): CFrame
	return leaf:GetAttribute(SHUT_AT) :: CFrame
end

local function hingeOf(leaf: BasePart): Vector3
	return leaf:GetAttribute(HINGE) :: Vector3
end

--[[
	Makes a leaf of a part, which is where it belongs while the door is shut. It
	turns on its attachment called Hinge, at one of its upright edges.
]]
function Module.hang(part: BasePart)
	local hinge = part:FindFirstChild("Hinge")
	if not (hinge and hinge:IsA("Attachment")) then
		error(`[Door] {part:GetFullName()} has no attachment called Hinge`, 2)
	end
	part:SetAttribute(SHUT_AT, part.CFrame)
	part:SetAttribute(HINGE, hinge.Position)
	part:SetAttribute(Module.GoalAttribute, 0)
	-- The tag comes last, so a device that hears of it can read the rest.
	part:AddTag(Module.Tag)
end

function Module.getGoal(leaf: BasePart): number
	return leaf:GetAttribute(Module.GoalAttribute) :: number
end

-- The goal that opens a leaf away from somebody who stands at from.
function Module.awayFrom(leaf: BasePart, from: Vector3): number
	local isBeforeIt = shutAt(leaf):PointToObjectSpace(from).Z < 0
	return if isBeforeIt == (hingeOf(leaf).X > 0) then OPEN else -OPEN
end

-- Puts a leaf at an angle, in degrees.
function Module.turn(leaf: BasePart, angle: number)
	local hinge = CFrame.new(hingeOf(leaf))
	leaf.CFrame = shutAt(leaf) * hinge * CFrame.Angles(0, math.rad(angle), 0) * hinge:Inverse()
end

-- Where a leaf is after so many seconds of its way from an angle to its goal.
function Module.angleAfter(from: number, goal: number, seconds: number): number
	local left = 1 - math.clamp(seconds / Module.SwingTime, 0, 1)
	return goal + (from - goal) * left * left
end

--[[
	Whether somebody is where the leaf goes when it shuts, or something that can
	move, such as a car or a wheel.
]]
function Module.isBlocked(leaf: BasePart): boolean
	local space = leaf.Size + Vector3.new(0, 0, 2 * ROOM)
	for _, part in workspace:GetPartBoundsInBox(shutAt(leaf), space) do
		if not part.Anchored then
			return true
		end
	end
	return false
end

return Module
