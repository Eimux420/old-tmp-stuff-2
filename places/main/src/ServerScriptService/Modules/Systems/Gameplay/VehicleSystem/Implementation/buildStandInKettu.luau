--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const Units = require("../SystemPackage/Units")
const VehicleCatalog = require("./VehicleCatalog")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")
const WheelRig = require("../SystemPackage/WheelRig")

const ORANGE = Color3.fromRGB(214, 92, 32)
const RUBBER = Color3.fromRGB(28, 28, 30)
const CHROME = Color3.fromRGB(196, 200, 206)
const VINYL = Color3.fromRGB(104, 68, 44)
const WOOD = Color3.fromRGB(126, 82, 48)
const STEEL_WHITE = Color3.fromRGB(236, 236, 230)
const GLASS = Color3.fromRGB(186, 208, 216)

-- The big parts, which throw the shadow for the whole car
const SHADOW_PARTS: { [string]: boolean } = {
	Door = true,
	Nose = true,
	Pillar = true,
	Roof = true,
	Tail = true,
	Tyre = true,
	Wing = true,
}

-- 1.6 m wide, 0.9 m high and 3.7 m long. The size and an even weight give the
-- car the turning inertia that VehicleCatalog names.
const MASS_BLOCK_SIZE = Vector3.new(1.6, 0.9, 3.7) / Units.MetresPerStud
const WHEEL_SIZE = Vector3.new(0.58, 2.07, 2.07)

--[[
	Builds a stand-in Kettu out of simple parts, with its zero point on the
	ground under its middle and its nose towards -z. Only the MassBlock has
	weight, and only the two hidden hulls touch the world.
]]
local function buildStandInKettu(paint: Color3?): Model
	local bodyColour = paint or ORANGE
	local vehicle = VehicleCatalog.Kettu
	local model = Instance.new("Model")
	model.Name = "Kettu"
	model:SetAttribute(VehicleSharedService.NameAttribute, "Kettu")
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local volume = MASS_BLOCK_SIZE.X * MASS_BLOCK_SIZE.Y * MASS_BLOCK_SIZE.Z
	local block = Instance.new("Part")
	block.Name = "MassBlock"
	block.Size = MASS_BLOCK_SIZE
	block.CFrame = CFrame.new(vehicle.CentreOfMass)
	block.Transparency = 1
	block.CanCollide = false
	block.CanTouch = false
	block.CanQuery = false
	block.CastShadow = false
	-- The strongest root keeps its weight, whatever else joins the car.
	block.RootPriority = 127
	local density = vehicle.Definition.Mass / Units.KilogramsPerMassUnit / volume
	block.CustomPhysicalProperties = PhysicalProperties.new(density, 0.3, 0)
	block.Parent = model
	model.PrimaryPart = block
	model.WorldPivot = CFrame.identity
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

	local function dress(new: BasePart, name: string, frame: CFrame, colour: Color3)
		new.Name = name
		new.CFrame = frame
		new.Color = colour
		new.Massless = true
		new.CanCollide = false
		new.CanTouch = false
		new.CanQuery = false
		new.CastShadow = SHADOW_PARTS[name] == true
		new.TopSurface = Enum.SurfaceType.Smooth
		new.BottomSurface = Enum.SurfaceType.Smooth
	end

	local function join(new: BasePart, to: BasePart)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = to
		weld.Part1 = new
		weld.Parent = new
		new.Parent = model
	end

	local function add(name: string, size: Vector3, frame: CFrame, colour: Color3): Part
		local new = Instance.new("Part")
		new.Size = size
		new.Material = Enum.Material.SmoothPlastic
		dress(new, name, frame, colour)
		join(new, block)
		return new
	end

	-- A round part with its flat faces to the left and right.
	local function addRound(name: string, size: Vector3, frame: CFrame, colour: Color3): Part
		local new = add(name, size, frame, colour)
		new.Shape = Enum.PartType.Cylinder
		return new
	end

	-- A beam from one point to another.
	local function addBeam(name: string, from: Vector3, to: Vector3, thick: number, colour: Color3)
		return add(
			name,
			Vector3.new(thick, thick, (to - from).Magnitude),
			CFrame.lookAt((from + to) / 2, to),
			colour
		)
	end

	local function addHull(name: string, size: Vector3, middle: Vector3)
		local hull = add(name, size, CFrame.new(middle), bodyColour)
		hull.Transparency = 1
		hull.CanCollide = true
		hull.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.2, 0, 1, 100)
	end
	addHull("HullLow", Vector3.new(5.4, 2, 14.1), Vector3.new(0, 1.8, 0))
	addHull("HullTop", Vector3.new(4.6, 2, 5.4), Vector3.new(0, 3.85, 0.6))

	-- The body
	add("Nose", Vector3.new(4, 2, 4.6), CFrame.new(0, 1.8, -4.7), bodyColour)
	add("Tail", Vector3.new(4, 2, 3.3), CFrame.new(0, 1.8, 5.35), bodyColour)
	add("Floor", Vector3.new(4.6, 0.2, 6.2), CFrame.new(0, 0.7, 0.6), RUBBER)
	add("Bonnet", Vector3.new(5.2, 0.16, 4.7), CFrame.new(0, 2.88, -4.72), bodyColour)
	add("Boot", Vector3.new(5.2, 0.16, 3.4), CFrame.new(0, 2.88, 5.35), bodyColour)
	add("Firewall", Vector3.new(5, 2, 0.2), CFrame.new(0, 1.8, -2.4), RUBBER)
	for _, side in { -1, 1 } do
		local x = side * 2.62
		add("Wing", Vector3.new(0.42, 0.62, 14.1), CFrame.new(x, 2.52, 0), bodyColour)
		add("NoseSide", Vector3.new(0.42, 1.5, 1.4), CFrame.new(x, 1.6, -6.35), bodyColour)
		add("Door", Vector3.new(0.42, 1.65, 5.9), CFrame.new(x, 1.45, 0), bodyColour)
		add("TailSide", Vector3.new(0.42, 1.5, 1.4), CFrame.new(x, 1.6, 6.35), bodyColour)
		add("Trim", Vector3.new(0.06, 0.12, 13.6), CFrame.new(side * 2.85, 2.2, 0), CHROME)
		add("Handle", Vector3.new(0.1, 0.12, 0.6), CFrame.new(side * 2.88, 2.45, 0.9), CHROME)
		add("Mirror", Vector3.new(0.5, 0.4, 0.15), CFrame.new(side * 3.0, 3.1, -1.9), CHROME)

		local belt, roof = side * 2.5, side * 2.15
		addBeam(
			"Pillar",
			Vector3.new(belt, 2.9, -2.35),
			Vector3.new(roof, 4.72, -1.35),
			0.2,
			bodyColour
		)
		addBeam(
			"Pillar",
			Vector3.new(belt, 2.9, 1.1),
			Vector3.new(roof, 4.72, 1.0),
			0.2,
			bodyColour
		)
		addBeam(
			"Pillar",
			Vector3.new(belt, 2.9, 3.75),
			Vector3.new(roof, 4.72, 2.75),
			0.26,
			bodyColour
		)
	end
	add("Roof", Vector3.new(4.6, 0.18, 4.4), CFrame.new(0, 4.8, 0.7), bodyColour)

	-- Not in the Glass material. Whatever is see-through vanishes behind it, such
	-- as the text on a sign.
	local function addGlass(name: string, size: Vector3, frame: CFrame)
		add(name, size, frame, GLASS).Transparency = 0.82
	end
	addGlass(
		"Windscreen",
		Vector3.new(4.5, 2.05, 0.06),
		CFrame.new(0, 3.8, -1.85) * CFrame.Angles(math.rad(-28.8), 0, 0)
	)
	addGlass(
		"RearWindow",
		Vector3.new(4.5, 2.05, 0.06),
		CFrame.new(0, 3.8, 3.25) * CFrame.Angles(math.rad(28.8), 0, 0)
	)

	-- The face and the tail
	add("Grille", Vector3.new(4.9, 0.9, 0.12), CFrame.new(0, 2.05, -7.06), CHROME)
	add("Bumper", Vector3.new(5.7, 0.34, 0.4), CFrame.new(0, 1.1, -7.2), CHROME)
	add("Bumper", Vector3.new(5.7, 0.34, 0.4), CFrame.new(0, 1.1, 7.2), CHROME)
	add("Plate", Vector3.new(1.6, 0.4, 0.1), CFrame.new(0, 1.65, 7.1), STEEL_WHITE)
	for _, side in { -1, 1 } do
		local lamp = addRound(
			"Headlight",
			Vector3.new(0.16, 0.86, 0.86),
			CFrame.new(side * 1.9, 2.05, -7.12) * CFrame.Angles(0, math.rad(90), 0),
			Color3.fromRGB(255, 246, 214)
		)
		lamp.Material = Enum.Material.Neon
		add(
			"TailLight",
			Vector3.new(0.9, 0.5, 0.12),
			CFrame.new(side * 2.05, 2.2, 7.08),
			Color3.fromRGB(176, 24, 24)
		)
	end

	-- What the driver sees: the dashboard with three gauges, and the wheel
	add("Dashboard", Vector3.new(4.7, 0.55, 0.7), CFrame.new(0, 2.68, -2.0), RUBBER)
	add("DashWood", Vector3.new(4.4, 0.2, 0.06), CFrame.new(0, 2.62, -1.63), WOOD)
	for index = -1, 1 do
		addRound(
			"Gauge",
			Vector3.new(0.06, 0.42, 0.42),
			CFrame.new(-1.15 + index * 0.5, 2.78, -1.62) * CFrame.Angles(0, math.rad(90), 0),
			STEEL_WHITE
		)
	end
	local wheelMiddle = CFrame.new(-1.15, 2.55, -1.2) * CFrame.Angles(math.rad(-22), 0, 0)
	for index = 1, 12 do
		add(
			"SteeringWheel",
			Vector3.new(0.4, 0.1, 0.1),
			wheelMiddle * CFrame.Angles(0, 0, index * math.pi / 6) * CFrame.new(0, 0.68, 0),
			RUBBER
		)
	end
	add("SteeringWheel", Vector3.new(1.3, 0.12, 0.08), wheelMiddle, RUBBER)

	local function addSeat(name: string, x: number, z: number, action: string)
		local seat = Instance.new("Seat")
		seat.Size = Vector3.new(1.7, 0.4, 1.7)
		seat.Material = Enum.Material.Leather
		dress(seat, name, CFrame.new(x, 1.15, z), VINYL)
		join(seat, block)
		add("SeatBack", Vector3.new(1.7, 2, 0.35), CFrame.new(x, 2.2, z + 0.95), VINYL)

		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = action
		prompt.ObjectText = "Kettu"
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.Parent = seat
	end
	addSeat(VehicleSharedService.DriverSeat, -1.15, 0.35, "Drive")
	addSeat("PassengerSeat", 1.15, 0.35, "Ride along")
	addSeat("RearSeatLeft", -1.15, 2.7, "Ride along")
	addSeat("RearSeatRight", 1.15, 2.7, "Ride along")

	for index, slot in WheelRig.Slots do
		local offset = Chassis.getWheelOffset(vehicle.Definition, index) / Units.MetresPerStud
		local place = vehicle.CentreOfMass + offset
		local tyre = Instance.new("Part")
		tyre.Shape = Enum.PartType.Cylinder
		tyre.Size = WHEEL_SIZE
		tyre.Material = Enum.Material.Rubber
		dress(tyre, "Tyre", CFrame.new(place), RUBBER)
		tyre.Parent = model
		local motor = Instance.new("Motor6D")
		motor.Name = slot
		motor.Part0 = block
		motor.Part1 = tyre
		motor.C0 = block.CFrame:Inverse() * CFrame.new(place)
		motor.Parent = block

		local function addToWheel(name: string, size: Vector3, frame: CFrame, colour: Color3): Part
			local new = Instance.new("Part")
			new.Size = size
			new.Material = Enum.Material.SmoothPlastic
			dress(new, name, CFrame.new(place) * frame, colour)
			join(new, tyre)
			return new
		end
		addToWheel("Rim", Vector3.new(0.6, 1.34, 1.34), CFrame.identity, STEEL_WHITE).Shape =
			Enum.PartType.Cylinder
		addToWheel("Hub", Vector3.new(0.68, 0.44, 0.44), CFrame.identity, CHROME).Shape =
			Enum.PartType.Cylinder
		for spoke = 0, 3 do
			addToWheel(
				"RimHole",
				Vector3.new(0.62, 0.24, 0.24),
				CFrame.Angles(spoke * math.pi / 2, 0, 0) * CFrame.new(0, 0.46, 0),
				RUBBER
			)
		end
	end
	return model
end

return buildStandInKettu
