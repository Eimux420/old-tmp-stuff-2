--!strict

const MooseCatalog = require("./MooseCatalog")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const setShine = require("./setShine")

type Joint = MooseCatalog.Joint
type Turns = { [Joint]: CFrame? }

const NAME = "moose"

-- Studs for one step with each leg, and how far a leg swings and a knee bends
const STRIDE = 10
const SWING = math.rad(20)
const BEND = math.rad(34)
const NOD = math.rad(3)
-- How far and how often a second it shakes its head
const SHAKE = math.rad(24)
const SHAKES = 2.5
-- A head that looks along the road, first one way and then the other
const LOOK = math.rad(32)
const LOOKS = 0.25
-- What headlights make of its dark coat
const SHINE: setShine.Look = {
	Colour = Color3.fromRGB(214, 176, 128),
	FarCover = 0.6,
	Brightness = 3.5,
	Range = 34,
	Lamp = Vector3.new(14, 7, 14),
	Aim = 5,
}

-- Half a step later than the others
const LEGS = {
	{ Hip = "HipFrontRight", Knee = "KneeFrontRight", Later = 0 },
	{ Hip = "HipBackLeft", Knee = "KneeBackLeft", Later = 0 },
	{ Hip = "HipFrontLeft", Knee = "KneeFrontLeft", Later = 1 },
	{ Hip = "HipBackRight", Knee = "KneeBackRight", Later = 1 },
} :: { { Hip: Joint, Knee: Joint, Later: number } }

--[[
	The moose on a player's device: the finished model, or plain shapes while there
	is none, and how it moves its legs and its head.
]]
local Module = {}
Module.__index = Module

export type Look = {
	-- Studs that it walked so far
	Walked: number,
	-- From 0 when it stands to 1 when it walks
	Pace: number,
	IsShaking: boolean,
	-- Any clock in seconds
	Time: number,
}

-- Rest is where the part is while the moose stands still.
type Piece = { Part: BasePart, Rest: CFrame, Joint: Joint? }

export type MooseModel = typeof(setmetatable(
	{} :: {
		Model: Model,
		_Pieces: { Piece },
		_Wall: Part,
	},
	Module
))

local function buildPlain(): Model
	local model = Instance.new("Model")
	for _, mesh in MooseCatalog.Meshes do
		local part = Instance.new("Part")
		part.Name = mesh.Name
		part.Color = mesh.Colour
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Size = mesh.Size
		part.CFrame = CFrame.new(mesh.Middle)
		if mesh.Lean then
			local lean = math.rad(mesh.Lean)
			part.Size = Vector3.new(mesh.Size.X / math.cos(lean) - 0.4, 0.4, mesh.Size.Z)
			part.CFrame *= CFrame.Angles(0, 0, lean)
		end
		part.Parent = model
	end
	-- As on the finished model, its place on the ground goes along with the body.
	local body = model:FindFirstChild("Body") :: BasePart
	body.PivotOffset = body.CFrame:Inverse()
	model.PrimaryPart = body
	return model
end

local function buildWall(): Part
	local wall = Instance.new("Part")
	wall.Name = "Wall"
	wall.Size = MooseCatalog.WallSize
	wall.Transparency = 1
	wall.CanQuery = false
	-- A car slides along it and doesn't stick.
	wall.CustomPhysicalProperties = PhysicalProperties.new(1, 0.1, 0, 100, 1)
	return wall
end

function Module.new(): MooseModel
	local model = Models:Get(NAME, buildPlain)
	local pivot = model:GetPivot()
	local pieces: { Piece } = {}
	for _, mesh in MooseCatalog.Meshes do
		-- Lilla has no antlers.
		local part = model:FindFirstChild(mesh.Name, true)
		if part and part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			table.insert(pieces, {
				Part = part,
				Rest = pivot:ToObjectSpace(part.CFrame),
				Joint = mesh.Joint,
			})
		end
	end
	local wall = buildWall()
	wall.Anchored = true
	wall.CanTouch = false
	wall.Parent = model
	return setmetatable({
		Model = model,
		_Pieces = pieces,
		_Wall = wall,
	}, Module)
end

--[[
	How each joint is turned, seen from the pivot. A front leg and the back leg
	across from it go together.
]]
function Module.getTurns(look: Look): Turns
	local phase = look.Walked / STRIDE * 2 * math.pi
	local headTurn = if look.IsShaking
		then SHAKE * math.sin(look.Time * SHAKES * 2 * math.pi)
		else (1 - look.Pace) * LOOK * math.sin(look.Time * LOOKS * 2 * math.pi)
	local own: Turns = {
		Neck = CFrame.Angles(look.Pace * NOD * math.sin(2 * phase), headTurn / 3, 0),
		Head = CFrame.Angles(0, headTurn, 0),
	}
	for _, leg in LEGS do
		local at = phase + leg.Later * math.pi
		own[leg.Hip] = CFrame.Angles(look.Pace * SWING * math.sin(at), 0, 0)
		-- The knee bends while its leg goes forward.
		own[leg.Knee] = CFrame.Angles(-look.Pace * BEND * math.max(math.cos(at), 0), 0, 0)
	end

	local turns: Turns = {}
	for _, joint in MooseCatalog.Joints do
		local before = if joint.On then turns[joint.On] :: CFrame else CFrame.identity
		local turn = own[joint.Name] :: CFrame
		turns[joint.Name] = before * CFrame.new(joint.At) * turn * CFrame.new(-joint.At)
	end
	return turns
end

-- Puts the moose at a place on the ground.
function Module.Pose(self: MooseModel, place: CFrame, look: Look)
	local turns = Module.getTurns(look)
	local parts: { BasePart } = { self._Wall }
	local places = { place * CFrame.new(MooseCatalog.WallMiddle) }
	for _, piece in self._Pieces do
		local turn = if piece.Joint then turns[piece.Joint] :: CFrame else CFrame.identity
		table.insert(parts, piece.Part)
		table.insert(places, place * turn * piece.Rest)
	end
	workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

-- From 0, as it is, to 1, not to be seen
function Module.SetFade(self: MooseModel, fade: number)
	for _, piece in self._Pieces do
		piece.Part.LocalTransparencyModifier = fade
	end
	self._Wall.CanCollide = fade < 1
end

-- How well headlights show it, from 0 for not at all to 1, and where their car is
function Module.SetLight(self: MooseModel, share: number, from: Vector3)
	setShine(self.Model, share, from, SHINE)
end

function Module.Destroy(self: MooseModel)
	self.Model:Destroy()
end

return Module
