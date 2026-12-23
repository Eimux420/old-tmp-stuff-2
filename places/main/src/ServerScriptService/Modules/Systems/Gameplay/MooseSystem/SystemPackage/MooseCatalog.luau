--!strict

--[[
	What the moose is made of and how it walks. The names, the sizes and the joints
	are those of the finished model "moose" (docs/specs/road-models.md), so that it
	takes the place of the plain one by itself. Everything is in studs from the
	pivot, on the ground under its middle. The moose looks to -z.
]]
local Module = {}

-- The one switch: false leaves the moose out of the game.
Module.IsOn = true

-- Studs a second
Module.Speed = 4.5
-- How far from the middle of the road it comes out of the forest and is gone again
Module.Start = 48
-- How far from the middle it stands and looks before it steps onto the road
Module.Edge = 23
-- It steps onto the road when a car is this many seconds away.
Module.GoSeconds = 6
-- Seconds that it shakes its head after a car drove into it
Module.ShakeSeconds = 2

-- The solid block that cars and people bump into. Its flat sides stand upright, so
-- no car can climb it.
Module.WallSize = Vector3.new(2.6, 8.4, 8.6)
Module.WallMiddle = Vector3.new(0, 4.4, 0.1)

const HIDE = Color3.fromRGB(74, 56, 44)
const DARK = Color3.fromRGB(58, 44, 36)
const LEG = Color3.fromRGB(128, 116, 104)
const ANTLER = Color3.fromRGB(176, 152, 118)

-- What a mesh turns with
export type Joint =
	"Neck"
	| "Head"
	| "HipFrontRight"
	| "KneeFrontRight"
	| "HipFrontLeft"
	| "KneeFrontLeft"
	| "HipBackRight"
	| "KneeBackRight"
	| "HipBackLeft"
	| "KneeBackLeft"

export type Mesh = {
	Name: string,
	Middle: Vector3,
	Size: Vector3,
	Colour: Color3,
	Joint: Joint?,
	-- Degrees that a plain antler leans, so that its thin plate fills the size
	Lean: number?,
}

Module.Meshes = {
	{
		Name = "Body",
		Middle = Vector3.new(0, 5.889, 0.669),
		Size = Vector3.new(2.415, 3.67, 7.963),
		Colour = HIDE,
	},
	{
		Name = "Neck",
		Middle = Vector3.new(0, 6.457, -2.895),
		Size = Vector3.new(1.663, 2.671, 2.395),
		Colour = HIDE,
		Joint = "Neck",
	},
	{
		Name = "Head",
		Middle = Vector3.new(0, 6.845, -5.226),
		Size = Vector3.new(2.32, 3.15, 4.08),
		Colour = DARK,
		Joint = "Head",
	},
	{
		Name = "AntlerRight",
		Middle = Vector3.new(1.838, 9.027, -4.327),
		Size = Vector3.new(3.484, 2.525, 1.646),
		Colour = ANTLER,
		Joint = "Head",
		Lean = 32,
	},
	-- Old Gunnar's crooked one
	{
		Name = "AntlerLeft",
		Middle = Vector3.new(-1.624, 7.633, -3.91),
		Size = Vector3.new(3.055, 1.68, 2.057),
		Colour = ANTLER,
		Joint = "Head",
		Lean = -24,
	},
	{
		Name = "LegFrontRight",
		Middle = Vector3.new(0.72, 3.665, -2),
		Size = Vector3.new(0.8, 2.47, 1.074),
		Colour = DARK,
		Joint = "HipFrontRight",
	},
	{
		Name = "ShinFrontRight",
		Middle = Vector3.new(0.72, 1.355, -2.115),
		Size = Vector3.new(0.5, 2.71, 0.674),
		Colour = LEG,
		Joint = "KneeFrontRight",
	},
	{
		Name = "LegFrontLeft",
		Middle = Vector3.new(-0.72, 3.665, -2),
		Size = Vector3.new(0.8, 2.47, 1.074),
		Colour = DARK,
		Joint = "HipFrontLeft",
	},
	{
		Name = "ShinFrontLeft",
		Middle = Vector3.new(-0.72, 1.355, -2.115),
		Size = Vector3.new(0.5, 2.71, 0.674),
		Colour = LEG,
		Joint = "KneeFrontLeft",
	},
	{
		Name = "LegBackRight",
		Middle = Vector3.new(0.72, 3.815, 2.95),
		Size = Vector3.new(0.8, 2.37, 1.173),
		Colour = DARK,
		Joint = "HipBackRight",
	},
	{
		Name = "ShinBackRight",
		Middle = Vector3.new(0.72, 1.455, 3.03),
		Size = Vector3.new(0.5, 2.91, 0.996),
		Colour = LEG,
		Joint = "KneeBackRight",
	},
	{
		Name = "LegBackLeft",
		Middle = Vector3.new(-0.72, 3.815, 2.95),
		Size = Vector3.new(0.8, 2.37, 1.173),
		Colour = DARK,
		Joint = "HipBackLeft",
	},
	{
		Name = "ShinBackLeft",
		Middle = Vector3.new(-0.72, 1.455, 3.03),
		Size = Vector3.new(0.5, 2.91, 0.996),
		Colour = LEG,
		Joint = "KneeBackLeft",
	},
} :: { Mesh }

-- Around where each joint turns, and what it hangs on. All turn around the
-- x-axis, and a joint comes after the one it hangs on.
Module.Joints = {
	{ Name = "Neck", At = Vector3.new(0, 6.45, -2.4) },
	{ Name = "Head", At = Vector3.new(0, 7.1, -3.65), On = "Neck" },
	{ Name = "HipFrontRight", At = Vector3.new(0.72, 4.9, -2) },
	{ Name = "KneeFrontRight", At = Vector3.new(0.72, 2.55, -2), On = "HipFrontRight" },
	{ Name = "HipFrontLeft", At = Vector3.new(-0.72, 4.9, -2) },
	{ Name = "KneeFrontLeft", At = Vector3.new(-0.72, 2.55, -2), On = "HipFrontLeft" },
	{ Name = "HipBackRight", At = Vector3.new(0.72, 5, 2.9) },
	{ Name = "KneeBackRight", At = Vector3.new(0.72, 2.75, 3.32), On = "HipBackRight" },
	{ Name = "HipBackLeft", At = Vector3.new(-0.72, 5, 2.9) },
	{ Name = "KneeBackLeft", At = Vector3.new(-0.72, 2.75, 3.32), On = "HipBackLeft" },
} :: { { Name: Joint, At: Vector3, On: Joint? } }

return Module
