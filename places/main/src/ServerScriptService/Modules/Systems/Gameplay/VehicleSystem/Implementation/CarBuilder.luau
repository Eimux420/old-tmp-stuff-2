--!strict

const CarDoors = require("../SystemPackage/CarDoors")
const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const Units = require("../SystemPackage/Units")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")
const VehicleTypes = require("../SystemPackage/VehicleTypes")
const WheelRig = require("../SystemPackage/WheelRig")

const SEAT_SIZE = Vector3.new(1.7, 0.4, 1.7)

--[[
	Builds a car model that the shared chassis can drive, out of simple parts.
	The model's zero point is on the ground under its middle, and its nose points
	towards -z. Only the MassBlock has weight, and only the hidden hulls touch
	the world.
]]
local Module = {}
Module.__index = Module

export type Options = {
	-- The vehicle's name in VehicleCatalog
	Name: string,
	Vehicle: VehicleTypes.Vehicle,
	-- In metres. The size and an even weight give the car its turning inertia,
	-- so they have to fit the one in VehicleCatalog.
	MassBlockSize: Vector3,
	-- The names of the big parts, which throw the shadow for the whole car
	ShadowParts: { [string]: boolean },
	HullColour: Color3,
}

export type CarBuilder = typeof(setmetatable(
	{} :: {
		Model: Model,
		Block: Part,
		_Options: Options,
	},
	Module
))

local function newMassBlock(options: Options): Part
	local size = options.MassBlockSize / Units.MetresPerStud
	local block = Instance.new("Part")
	block.Name = "MassBlock"
	block.Size = size
	block.CFrame = CFrame.new(options.Vehicle.CentreOfMass)
	block.Transparency = 1
	block.CanCollide = false
	block.CanTouch = false
	block.CanQuery = false
	block.CastShadow = false
	-- The strongest root keeps its weight, whatever else joins the car.
	block.RootPriority = 127
	local mass = options.Vehicle.Definition.Mass / Units.KilogramsPerMassUnit
	local density = mass / (size.X * size.Y * size.Z)
	block.CustomPhysicalProperties = PhysicalProperties.new(density, 0.3, 0)
	block.PivotOffset = block.CFrame:Inverse()

	local centre = Instance.new("Attachment")
	centre.Name = "Centre"
	centre.Parent = block
	local force = Instance.new("VectorForce")
	force.Attachment0 = centre
	force.ApplyAtCenterOfMass = true
	force.RelativeTo = Enum.ActuatorRelativeTo.World
	force.Force = Vector3.zero
	force.Parent = block
	local torque = Instance.new("Torque")
	torque.Attachment0 = centre
	torque.RelativeTo = Enum.ActuatorRelativeTo.World
	torque.Torque = Vector3.zero
	torque.Parent = block
	return block
end

function Module.new(options: Options): CarBuilder
	local model = Instance.new("Model")
	model.Name = options.Name
	model:SetAttribute(VehicleSharedService.NameAttribute, options.Name)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local block = newMassBlock(options)
	block.Parent = model
	model.PrimaryPart = block
	model.WorldPivot = CFrame.identity
	return setmetatable({
		Model = model,
		Block = block,
		_Options = options,
	}, Module)
end

local function dress(self: CarBuilder, new: BasePart, name: string, frame: CFrame, colour: Color3)
	new.Name = name
	new.CFrame = frame
	new.Color = colour
	new.Massless = true
	new.CanCollide = false
	new.CanTouch = false
	new.CanQuery = false
	new.CastShadow = self._Options.ShadowParts[name] == true
	new.TopSurface = Enum.SurfaceType.Smooth
	new.BottomSurface = Enum.SurfaceType.Smooth
end

local function join(new: BasePart, to: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = to
	weld.Part1 = new
	weld.Parent = new
end

-- Adds a block to the car, or to another part of it, such as a wheel.
function Module.Add(
	self: CarBuilder,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	to: BasePart?
): Part
	local new = Instance.new("Part")
	new.Size = size
	new.Material = Enum.Material.SmoothPlastic
	dress(self, new, name, frame, colour)
	join(new, to or self.Block)
	new.Parent = self.Model
	return new
end

-- A round part with its flat faces to the left and right.
function Module.AddRound(
	self: CarBuilder,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	to: BasePart?
): Part
	local new = self:Add(name, size, frame, colour, to)
	new.Shape = Enum.PartType.Cylinder
	return new
end

-- A beam from one point to another.
function Module.AddBeam(
	self: CarBuilder,
	name: string,
	from: Vector3,
	to: Vector3,
	thick: number,
	colour: Color3
): Part
	return self:Add(
		name,
		Vector3.new(thick, thick, (to - from).Magnitude),
		CFrame.lookAt((from + to) / 2, to),
		colour
	)
end

--[[
	Glass to look through. Not in the Glass material, because whatever is
	see-through vanishes behind it, such as the text on a sign.
]]
function Module.AddGlass(
	self: CarBuilder,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3
): Part
	local glass = self:Add(name, size, frame, colour)
	glass.Transparency = 0.82
	return glass
end

-- A hidden block that touches the world.
function Module.AddHull(self: CarBuilder, name: string, size: Vector3, middle: Vector3)
	local hull = self:Add(name, size, CFrame.new(middle), self._Options.HullColour)
	hull.Transparency = 1
	hull.CanCollide = true
	hull.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.2, 0, 1, 100)
end

-- A named point on the car, for whatever comes to sit there.
function Module.AddPoint(self: CarBuilder, name: string, place: Vector3)
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = self.Block.CFrame:PointToObjectSpace(place)
	point.Parent = self.Block
end

-- A seat with a button to sit down on it.
function Module.AddSeat(
	self: CarBuilder,
	name: string,
	place: Vector3,
	colour: Color3,
	thing: string,
	action: string
): Seat
	local seat = Instance.new("Seat")
	seat.Size = SEAT_SIZE
	seat.Material = Enum.Material.Leather
	dress(self, seat, name, CFrame.new(place), colour)
	join(seat, self.Block)
	seat.Parent = self.Model

	-- The server makes the seat's button of this.
	seat:SetAttribute(VehicleSharedService.SeatAttributes.Action, action)
	seat:SetAttribute(VehicleSharedService.SeatAttributes.Thing, thing)
	return seat
end

--[[
	A part that moves on the car, on a Motor6D with its name. The motor turns and
	pushes it along the car's own axes, whichever way the part itself lies.
]]
function Module.AddMover(
	self: CarBuilder,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3
): Part
	local new = Instance.new("Part")
	new.Size = size
	new.Material = Enum.Material.SmoothPlastic
	dress(self, new, name, frame, colour)
	new.Parent = self.Model
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = self.Block
	motor.Part1 = new
	motor.C0 = self.Block.CFrame:Inverse() * CFrame.new(frame.Position)
	motor.C1 = frame.Rotation:Inverse()
	motor.Parent = self.Block
	return new
end

-- The tyre of one wheel, in the order of WheelRig.Slots. It hangs on a Motor6D
-- with the slot's name, right where the chassis has the wheel.
function Module.AddTyre(self: CarBuilder, index: number, size: Vector3, colour: Color3): Part
	local vehicle, block = self._Options.Vehicle, self.Block
	local offset = Chassis.getWheelOffset(vehicle.Definition, index) / Units.MetresPerStud
	local place = vehicle.CentreOfMass + offset
	local tyre = Instance.new("Part")
	tyre.Shape = Enum.PartType.Cylinder
	tyre.Size = size
	tyre.Material = Enum.Material.Rubber
	dress(self, tyre, "Tyre", CFrame.new(place), colour)
	tyre.Parent = self.Model
	local motor = Instance.new("Motor6D")
	motor.Name = WheelRig.Slots[index]
	motor.Part0 = block
	motor.Part1 = tyre
	motor.C0 = block.CFrame:Inverse() * CFrame.new(place)
	motor.Parent = block
	return tyre
end

-- Takes a block away, with everything that hangs on it.
local function takeAway(self: CarBuilder, block: BasePart)
	for _, other in self.Model:GetDescendants() do
		if other:IsA("WeldConstraint") and other.Part0 == block and other.Part1 then
			other.Part1:Destroy()
		end
	end
	block:Destroy()
end

-- Moves a block of the car to another place in the world.
function Module.MoveTo(self: CarBuilder, block: BasePart, at: CFrame)
	local weld = block:FindFirstChildOfClass("WeldConstraint")
	if weld then
		weld:Destroy()
	end
	block.CFrame = at
	join(block, self.Block)
end

--[[
	Puts finished models in the place of everything a player sees of the body, and
	answers with them by their names. The hulls, the seats, the wheels, the points
	and what moves stay. Each model's zero point goes to at, counted from the car's.
]]
function Module.DressBody(
	self: CarBuilder,
	parts: { { Name: string, At: CFrame } }
): { [string]: Model }
	local old = self.Model:FindFirstChild("Body")
	if old then
		old:Destroy()
	end
	local body = Instance.new("Model")
	body.Name = "Body"
	local dressed: { [string]: Model } = {}
	for _, part in parts do
		local model = FinishedBody.new(part.Name, self.Model:GetPivot() * part.At)
		dressed[part.Name] = model
		model.Parent = body
	end
	body.Parent = self.Model
	return dressed
end

-- Hangs a piece on a motor of the car, right where the piece is now.
local function hang(self: CarBuilder, motor: Motor6D, piece: BasePart, at: CFrame)
	motor.C0 = self.Block.CFrame:ToObjectSpace(at)
	motor.C1 = piece.CFrame:ToObjectSpace(at)
	motor.Part1 = piece
	piece.Parent = self.Model
end

--[[
	Hangs a piece of a finished model on a motor of the car, in the place of its
	block. at is where it turns or slides in the world: along +Z, or around its own
	axes as the block did.
]]
function Module.SwapMover(self: CarBuilder, name: string, model: Model, mesh: string, at: CFrame)
	local motor = self.Block:FindFirstChild(name)
	assert(motor and motor:IsA("Motor6D"), `the car has no motor {name}`)
	local old = motor.Part1
	hang(self, motor, FinishedBody.free(model, mesh), at)
	if old then
		takeAway(self, old)
	end
end

--[[
	The same for a piece that stands still on the plain car, so it has no motor
	yet. It gets a new one with this name.
]]
function Module.HangMover(
	self: CarBuilder,
	name: string,
	model: Model,
	mesh: string,
	at: CFrame
): Motor6D
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = self.Block
	hang(self, motor, FinishedBody.free(model, mesh), at)
	motor.Parent = self.Block
	return motor
end

--[[
	The same for a door that swings by itself (CarDoors), at the model's point with
	this name. Its glass goes with it. Both stay in the model, with the rest of what
	a player sees of the body.
]]
function Module.HangDoor(self: CarBuilder, name: string, model: Model, mesh: string, glass: string)
	local hinges = FinishedBody.pointOf(model, name).Position
	local pane = FinishedBody.free(model, glass)
	local motor = self:HangMover(name, model, mesh, CFrame.new(hinges))
	local door = motor.Part1 :: BasePart
	join(pane, door)
	door.Parent = model
	pane.Parent = model
	motor:AddTag(CarDoors.Tag)
end

--[[
	Hangs a finished wheel on each of the four motors. Its outer side is +X, so
	those on the left are turned round. The motor's C0 stays, because the wheels
	turn and steer by it.
]]
function Module.SwapWheels(self: CarBuilder, name: string)
	for _, slot in WheelRig.Slots do
		local motor = self.Block:FindFirstChild(slot)
		assert(motor and motor:IsA("Motor6D"), `the car has no motor {slot}`)
		local hub = self.Block.CFrame * motor.C0
		local isLeft = motor.C0.Position.X < 0
		local place = if isLeft then hub * CFrame.Angles(0, math.pi, 0) else hub
		local wheel = FinishedBody.new(name, place)
		wheel.Name = "Wheel"
		local root = wheel.PrimaryPart :: BasePart
		local old = motor.Part1
		motor.C1 = root.CFrame:ToObjectSpace(hub)
		motor.Part1 = root
		wheel.Parent = self.Model
		if old then
			takeAway(self, old)
		end
	end
end

-- Holds the finished body fast, once everything that moves is out of it.
function Module.JoinBody(self: CarBuilder, dressed: { [string]: Model })
	for _, model in dressed do
		FinishedBody.join(model, self.Block, model.Parent :: Instance)
	end
end

return Module
