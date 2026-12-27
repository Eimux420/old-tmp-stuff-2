--!strict

--[[
	The gloved hand that holds a tool on a bolt in Work mode, and the sleeve behind it.
	The player's body stands beside the car then, and the camera is close to the bolts,
	so this is not the hand of the body. The sleeve has the colour of whoever works
	there, and it fades out, so it hides little of the car.
]]
local Module = {}
Module.__index = Module

const GLOVE = Color3.fromRGB(184, 137, 78)
const KNITTED = Color3.fromRGB(58, 56, 54)

-- The fist is seen from the middle of the handle in it, in studs: +Y goes along the
-- handle to the thumb, +Z to the wrist, and the back of the hand is at +X.

-- A finger goes through these points around the handle, from its knuckle to its tip,
-- and the four of them lie over each other at these heights.
const FINGER = {
	Vector3.new(0.16, 0, 0.04),
	Vector3.new(0.14, 0, -0.12),
	Vector3.new(0, 0, -0.18),
	Vector3.new(-0.14, 0, -0.1),
	Vector3.new(-0.13, 0, 0.05),
}
const FINGERS = { 0.155, 0.052, -0.052, -0.155 }
const FINGER_WIDTH = 0.11
const THUMB = {
	Vector3.new(0.08, 0.2, 0.2),
	Vector3.new(-0.08, 0.25, 0.1),
	Vector3.new(-0.17, 0.22, -0.05),
}
const THUMB_WIDTH = 0.12
-- The palm, and what goes from it to the wrist
const PALM_SIZE, PALM = Vector3.new(0.14, 0.42, 0.28), Vector3.new(0.14, 0, 0.1)
const HEEL_SIZE, HEEL = Vector3.new(0.24, 0.34, 0.2), Vector3.new(0.06, 0, 0.22)
const WRIST = Vector3.new(0.03, 0, 0.4)
const CUFF_WIDTH, CUFF_LENGTH = 0.34, 0.12

type Stretch = { Length: number, Transparency: number }

-- The sleeve from the wrist on. It is all there at first, and then less and less.
const SLEEVE_WIDTH = 0.35
const SLEEVE: { Stretch } = {
	{ Length = 0.34, Transparency = 0 },
	{ Length = 0.14, Transparency = 0.2 },
	{ Length = 0.14, Transparency = 0.4 },
	{ Length = 0.14, Transparency = 0.6 },
	{ Length = 0.14, Transparency = 0.78 },
	{ Length = 0.14, Transparency = 0.9 },
}

export type WorkHand = typeof(setmetatable(
	{} :: {
		Model: Model,
		Fist: Model,
		-- Its pivot is at the wrist and looks to the elbow.
		Sleeve: Model,
	},
	Module
))

local function newModel(parent: Instance, name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.WorldPivot = CFrame.identity
	model.Parent = parent
	return model
end

local function newPart(model: Model, colour: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Color = colour
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	return part
end

local function addBlock(model: Model, size: Vector3, at: Vector3)
	local block = newPart(model, GLOVE, Enum.Material.Leather)
	block.Size = size
	block.CFrame = CFrame.new(at)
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
local function addFinger(model: Model, width: number, points: { Vector3 }, height: number)
	local up = Vector3.new(0, height, 0)
	for index, point in points do
		round(newPart(model, GLOVE, Enum.Material.Leather), width, point + up)
		local before = points[index - 1]
		if before then
			lay(newPart(model, GLOVE, Enum.Material.Leather), width, before + up, point + up)
		end
	end
end

local function buildFist(fist: Model)
	addBlock(fist, PALM_SIZE, PALM)
	addBlock(fist, HEEL_SIZE, HEEL)
	for _, height in FINGERS do
		addFinger(fist, FINGER_WIDTH, FINGER, height)
	end
	addFinger(fist, THUMB_WIDTH, THUMB, 0)
	local cuff = newPart(fist, KNITTED, Enum.Material.Fabric)
	lay(cuff, CUFF_WIDTH, WRIST - Vector3.new(0, 0, CUFF_LENGTH), WRIST)
	-- It fills the bend between the fist and the sleeve.
	round(newPart(fist, KNITTED, Enum.Material.Fabric), CUFF_WIDTH, WRIST)
end

local function buildSleeve(sleeve: Model, colour: Color3)
	local from = Vector3.zero
	for _, stretch in SLEEVE do
		local to = from - Vector3.new(0, 0, stretch.Length)
		local piece = newPart(sleeve, colour, Enum.Material.Fabric)
		piece.Transparency = stretch.Transparency
		lay(piece, SLEEVE_WIDTH, from, to)
		from = to
	end
end

--[[
	Makes a hand whose sleeve has this colour. Place puts it on a handle.
]]
function Module.new(colour: Color3): WorkHand
	local model = Instance.new("Model")
	model.Name = "Hand on the tool"
	local fist, sleeve = newModel(model, "Fist"), newModel(model, "Sleeve")
	buildFist(fist)
	buildSleeve(sleeve, colour)
	model.Parent = workspace
	return setmetatable({ Model = model, Fist = fist, Sleeve = sleeve }, Module)
end

--[[
	How a fist is turned around a handle. thumb is the way along the handle that the
	thumb points, and arm the way to the elbow. The wrist looks to the elbow as far as
	the handle lets it.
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
	Puts the fist around a handle at this place, with the thumb this way along it. arm
	is the way from there to the elbow.
]]
function Module.Place(self: WorkHand, at: Vector3, thumb: Vector3, arm: Vector3)
	local fist = CFrame.new(at) * Module.turnOf(thumb, arm)
	self.Fist:PivotTo(fist)
	self.Sleeve:PivotTo(CFrame.lookAlong(fist * WRIST, arm))
end

function Module.Destroy(self: WorkHand)
	self.Model:Destroy()
end

return Module
