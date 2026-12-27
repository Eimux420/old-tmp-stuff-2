--!strict

--[[
	A hand in a work glove with a piece of sleeve behind it: what players see of their
	own arms. Roblox hides their real body in first person and Work mode, and many of
	those have a plain block for a hand. The sleeve has the player's colour in the crew.
]]
local Module = {}
Module.__index = Module

const GLOVE = Color3.fromRGB(184, 137, 78)
const KNITTED = Color3.fromRGB(58, 56, 54)

-- A right hand, in studs: -Z goes along the fingers, +Y to the thumb, and the back of
-- the hand is at +X. A left hand is the same with X turned around.

export type Pose = "Round" | "Flat" | "Pinch"

type Shape = {
	-- Each finger goes through these points, from its knuckle to its tip.
	Finger: { Vector3 },
	-- How long each finger is, as a share of that
	Lengths: { number },
	Thumb: { Vector3 },
	PalmSize: Vector3,
	Palm: Vector3,
	Heel: Vector3,
	Wrist: Vector3,
}

const SHAPES: { [Pose]: Shape } = {
	-- Around a handle, which lies along Y through the middle
	Round = {
		Finger = {
			Vector3.new(0.16, 0, 0.04),
			Vector3.new(0.14, 0, -0.12),
			Vector3.new(0, 0, -0.18),
			Vector3.new(-0.14, 0, -0.1),
			Vector3.new(-0.13, 0, 0.05),
		},
		Lengths = { 1, 1, 1, 1 },
		Thumb = {
			Vector3.new(0.08, 0.2, 0.2),
			Vector3.new(-0.08, 0.25, 0.1),
			Vector3.new(-0.17, 0.22, -0.05),
		},
		PalmSize = Vector3.new(0.14, 0.42, 0.28),
		Palm = Vector3.new(0.14, 0, 0.1),
		Heel = Vector3.new(0.06, 0, 0.22),
		Wrist = Vector3.new(0.03, 0, 0.4),
	},
	-- On a side, which is at X = 0
	Flat = {
		Finger = {
			Vector3.new(0.08, 0, 0),
			Vector3.new(0.08, 0, -0.17),
			Vector3.new(0.06, 0, -0.33),
			Vector3.new(0.02, 0, -0.42),
		},
		Lengths = { 0.92, 1, 0.94, 0.78 },
		Thumb = {
			Vector3.new(0.1, 0.18, 0.2),
			Vector3.new(0.09, 0.31, 0.08),
			Vector3.new(0.06, 0.34, -0.08),
		},
		PalmSize = Vector3.new(0.15, 0.42, 0.34),
		Palm = Vector3.new(0.085, 0, 0.11),
		Heel = Vector3.new(0.1, 0, 0.28),
		Wrist = Vector3.new(0.1, 0, 0.46),
	},
	-- Around something small, which is in the middle between the thumb and the fingers
	Pinch = {
		Finger = {
			Vector3.new(0.18, 0, 0.24),
			Vector3.new(0.22, 0, 0.08),
			Vector3.new(0.17, 0, -0.05),
			Vector3.new(0.09, 0, -0.1),
		},
		Lengths = { 1, 1, 0.95, 0.82 },
		Thumb = {
			Vector3.new(0.06, 0.2, 0.3),
			Vector3.new(-0.09, 0.17, 0.17),
			Vector3.new(-0.1, 0.06, 0.02),
		},
		PalmSize = Vector3.new(0.15, 0.42, 0.3),
		Palm = Vector3.new(0.17, 0, 0.38),
		Heel = Vector3.new(0.13, 0, 0.55),
		Wrist = Vector3.new(0.1, 0, 0.72),
	},
}

-- The four fingers lie over each other at these heights, from the thumb down.
const FINGERS = { 0.155, 0.052, -0.052, -0.155 }
const FINGER_WIDTH, THUMB_WIDTH = 0.11, 0.12
const HEEL_SIZE = Vector3.new(0.22, 0.34, 0.2)
const CUFF_WIDTH, CUFF_LENGTH = 0.34, 0.12

-- From the wrist on, a sleeve is all there, and then it fades out in steps.
const SLEEVE_WIDTH = 0.35
const FADE = { 0.2, 0.4, 0.6, 0.78, 0.9 }
const FADE_STEP = 0.14

export type Look = {
	Colour: Color3, -- of the sleeve
	Sleeve: number, -- studs before it fades out
	Pose: Pose,
	IsLeft: boolean?,
}

export type GlovedHand = typeof(setmetatable(
	{} :: {
		Model: Model,
		-- Each has its own parts fast to it, so all of them move with these two. The
		-- one of the sleeve is at the wrist and looks to the elbow.
		Glove: Part,
		Sleeve: Part,
		Wrist: Vector3,
	},
	Module
))

local function bare(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

local function newRoot(model: Model, name: string): Part
	local root = bare(name)
	root.Anchored = true
	root.Transparency = 1
	root.Size = Vector3.one * 0.05
	root.CFrame = CFrame.identity
	root.Parent = model
	return root
end

-- A piece of the glove or the sleeve. It is put in its place first, and then holdAll
-- makes it fast.
local function newPart(root: Part, colour: Color3, material: Enum.Material): Part
	local part = bare("Piece")
	part.Massless = true
	part.Color = colour
	part.Material = material
	part.Parent = root
	return part
end

local function holdAll(root: Part)
	for _, part in root:GetChildren() do
		if part:IsA("BasePart") then
			local weld = Instance.new("Weld")
			weld.Part0 = root
			weld.Part1 = part
			weld.C0 = part.CFrame
			weld.Parent = part
		end
	end
end

local function round(ball: Part, width: number, at: Vector3)
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.one * width
	ball.CFrame = CFrame.new(at)
end

-- Makes a part a cylinder from one point to the other. Roblox's cylinders lie along X.
local function lay(rod: Part, width: number, from: Vector3, to: Vector3)
	rod.Shape = Enum.PartType.Cylinder
	rod.Size = Vector3.new((to - from).Magnitude, width, width)
	rod.CFrame = CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.pi / 2, 0)
end

-- A finger that bends at each of these points
local function addFinger(root: Part, width: number, points: { Vector3 })
	for index, point in points do
		round(newPart(root, GLOVE, Enum.Material.Leather), width, point)
		local before = points[index - 1]
		if before then
			lay(newPart(root, GLOVE, Enum.Material.Leather), width, before, point)
		end
	end
end

local function buildGlove(root: Part, shape: Shape, mirror: Vector3)
	for _, block in { { shape.PalmSize, shape.Palm }, { HEEL_SIZE, shape.Heel } } do
		local part = newPart(root, GLOVE, Enum.Material.Leather)
		part.Size = block[1]
		part.CFrame = CFrame.new(block[2] * mirror)
	end
	local knuckle = shape.Finger[1]
	for number, height in FINGERS do
		local points: { Vector3 } = {}
		for _, point in shape.Finger do
			local along = knuckle:Lerp(point, shape.Lengths[number])
			table.insert(points, (along + Vector3.new(0, height, 0)) * mirror)
		end
		addFinger(root, FINGER_WIDTH, points)
	end
	local thumb: { Vector3 } = {}
	for _, point in shape.Thumb do
		table.insert(thumb, point * mirror)
	end
	addFinger(root, THUMB_WIDTH, thumb)

	local wrist = shape.Wrist * mirror
	local cuff = newPart(root, KNITTED, Enum.Material.Fabric)
	lay(cuff, CUFF_WIDTH, wrist - Vector3.new(0, 0, CUFF_LENGTH), wrist)
	-- It fills the bend between the glove and the sleeve.
	round(newPart(root, KNITTED, Enum.Material.Fabric), CUFF_WIDTH, wrist)
	holdAll(root)
end

local function buildSleeve(root: Part, colour: Color3, length: number)
	local from = Vector3.zero
	local function add(long: number, transparency: number)
		local to = from - Vector3.new(0, 0, long)
		local piece = newPart(root, colour, Enum.Material.Fabric)
		piece.Transparency = transparency
		lay(piece, SLEEVE_WIDTH, from, to)
		from = to
	end
	add(length, 0)
	for _, transparency in FADE do
		add(FADE_STEP, transparency)
	end
	holdAll(root)
end

--[[
	Makes a hand that nobody sees yet: Show shows it.
]]
function Module.new(look: Look): GlovedHand
	local model = Instance.new("Model")
	model.Name = "Gloved hand"
	local glove, sleeve = newRoot(model, "Glove"), newRoot(model, "Sleeve")
	local shape = SHAPES[look.Pose]
	local mirror = Vector3.new(if look.IsLeft then -1 else 1, 1, 1)
	buildGlove(glove, shape, mirror)
	buildSleeve(sleeve, look.Colour, look.Sleeve)
	return setmetatable({
		Model = model,
		Glove = glove,
		Sleeve = sleeve,
		Wrist = shape.Wrist * mirror,
	}, Module)
end

--[[
	How a round hand is turned around a handle. thumb is the way along the handle that
	the thumb points, and arm the way to the elbow. The wrist looks to the elbow as far
	as the handle lets it.
]]
function Module.turnOf(thumb: Vector3, arm: Vector3): CFrame
	local up = thumb.Unit
	local back = arm - up * arm:Dot(up)
	if back.Magnitude < 0.001 then
		-- The arm lies along the handle, so any side will do.
		back = up:Cross(if math.abs(up.X) < 0.9 then Vector3.xAxis else Vector3.yAxis)
	end
	return CFrame.fromMatrix(Vector3.zero, up:Cross(back.Unit), up, back.Unit)
end

--[[
	Puts the hand at a place in the world. The sleeve goes from its wrist to the elbow.
]]
function Module.Place(self: GlovedHand, at: CFrame, elbow: Vector3)
	self.Glove.CFrame = at
	self.Sleeve.CFrame = CFrame.lookAt(at * self.Wrist, elbow)
end

function Module.Show(self: GlovedHand, isShown: boolean)
	self.Model.Parent = if isShown then workspace else nil
end

function Module.Destroy(self: GlovedHand)
	self.Model:Destroy()
end

return Module
