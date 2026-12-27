--!strict

const CarBuilder = require("./CarBuilder")
const FinishedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/FinishedBody"
)
const VehicleCatalog = require("./VehicleCatalog")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")
const WheelRig = require("../SystemPackage/WheelRig")

const BODY = Color3.fromRGB(150, 152, 156)
const TRIM = Color3.fromRGB(104, 106, 112)
const DARK = Color3.fromRGB(58, 60, 64)
const RUBBER = Color3.fromRGB(28, 28, 30)
const PALE = Color3.fromRGB(206, 208, 212)
const GLASS = Color3.fromRGB(186, 208, 216)
const WOOD = Color3.fromRGB(140, 104, 70)
const LAMP = Color3.fromRGB(255, 246, 214)
const TAIL_LAMP = Color3.fromRGB(176, 24, 24)
const FAN = Color3.fromRGB(214, 176, 60)
const TAPE = Color3.fromRGB(236, 221, 174)
-- The dials stand on the dashboard and lean towards the driver.
const DIALS = CFrame.new(-1.85, 4.25, -4.5) * CFrame.Angles(math.rad(-18), 0, 0)

-- The glass over the finished gauges
const DIALS_SIZE = Vector3.new(1.72, 0.52, 0.04)

-- The big parts, which throw the shadow for the whole van
const SHADOW_PARTS: { [string]: boolean } = {
	BackDoor = true,
	Bonnet = true,
	Door = true,
	Nose = true,
	Pillar = true,
	Roof = true,
	Side = true,
	Tyre = true,
}

const MASS_BLOCK_SIZE = Vector3.new(1.75, 1.2, 4.1)
const WHEEL_SIZE = Vector3.new(0.66, 2.21, 2.21)
const PROMPT_NAME = "Valko van"
-- Studs from the ground to the floor of the cargo bay
const BAY_FLOOR = 2.1
-- The box that a friend sits on, behind the front seats
const BOX_PLACE = Vector3.new(1, BAY_FLOOR, 1.3)
const BOX_HEIGHT = 0.85
-- Where things lie in the cargo bay: the first two behind the box, the other two
-- at the back doors
const CARGO_PLACES = {
	Vector3.new(-1.1, BAY_FLOOR, 3.7),
	Vector3.new(1.1, BAY_FLOOR, 3.7),
	Vector3.new(-1.1, BAY_FLOOR, 6.4),
	Vector3.new(1.1, BAY_FLOOR, 6.4),
}
-- Between the wheel arches there is no room for more.
const CARGO_SIZE = 2.1
-- Where the petrol goes in, behind the right back wheel, as on the finished van
const PETROL_CAP = Vector3.new(3.14, 2.6, 6.75)
-- The lamps at the back that shine, over the red and the white of the painted ones
const REAR_LAMPS: { [string]: { Y: number, Height: number } } = {
	RearRed = { Y = 2.64, Height = 0.56 },
	RearWhite = { Y = 2.18, Height = 0.28 },
}
-- How far back they lie, just outside the glass of the finished van and the blocks
-- of the plain one
const FINISHED_LAMPS_BACK = 7.925
const PLAIN_LAMPS_BACK = 8.11
-- The heater that is painted on the finished dashboard, which leans a bit forwards
const HEATER = CFrame.new(-0.2, 3.23, -4.05) * CFrame.Angles(math.rad(20), 0, 0)
const HEATER_SIZE = Vector3.new(0.84, 0.28, 0.02)
-- Right behind the glass of the windscreen, and reaching into its frame
const FROST = CFrame.new(0, 5.06, -4.82) * CFrame.Angles(math.rad(19.65), 0, 0)
const FROST_SIZE = Vector3.new(5.56, 2.95, 0.02)
-- The tape around the rim of the finished steering wheel: degrees from its top, and
-- studs along the rim. No gap is so wide that a driver who looks ahead sees none.
const WHEEL_TAPES = {
	{ At = 0, Wide = 0.18 },
	{ At = 53, Wide = 0.11 },
	{ At = 108, Wide = 0.15 },
	{ At = 161, Wide = 0.11 },
	{ At = -158, Wide = 0.15 },
	{ At = -107, Wide = 0.11 },
	{ At = -51, Wide = 0.14 },
}
-- From the middle of the wheel to the middle of its rim, and a bit more than the rim
-- is thick
const RIM_RADIUS, TAPE_THICK = 0.73, 0.132

-- What a cold start moves and shows. Each one hangs on a Motor6D or stays beside
-- the Body, so it is still there with the finished van.
local function addEngineThings(van: CarBuilder.CarBuilder)
	local toBack = CFrame.Angles(0, math.rad(90), 0)
	local knob = CFrame.new(0, 4.25, -4.4)
	local choke = van:AddMover("choke_knob", Vector3.new(0.2, 0.32, 0.32), knob * toBack, RUBBER)
	choke.Shape = Enum.PartType.Cylinder
	van:AddRound(
		"ChokeRod",
		Vector3.new(0.8, 0.09, 0.09),
		knob * CFrame.new(0, 0, -0.4) * toBack,
		PALE,
		choke
	)
	van:AddMover("key", Vector3.new(0.07, 0.28, 0.24), CFrame.new(-0.4, 4.25, -4.4), PALE)
	van:AddMover(
		"gas_pedal",
		Vector3.new(0.4, 0.7, 0.1),
		CFrame.new(-1.3, 1.6, -4.75) * CFrame.Angles(math.rad(-35), 0, 0),
		RUBBER
	)
	local fan =
		van:AddMover("fan", Vector3.new(0.06, 0.3, 0.3), CFrame.new(0, 2.25, -8.1) * toBack, TRIM)
	for blade = 0, 3 do
		van:Add(
			"Blade",
			Vector3.new(0.26, 0.42, 0.04),
			CFrame.new(0, 2.25, -8.1)
				* CFrame.Angles(0, 0, blade * math.pi / 2)
				* CFrame.new(0, 0.33, 0)
				* CFrame.Angles(0, math.rad(20), 0),
			FAN,
			fan
		)
	end
	van:Add("Gauges", Vector3.new(2.3, 0.7, 0.04), DIALS, RUBBER)
	van:AddPoint("engine", Vector3.new(0, 2.3, -6.5))
	van:AddPoint("exhaust", Vector3.new(-2.2, 0.75, 8.3))
end

-- What a player sees of a seat belongs to the Body, so it goes with it.
local function addHiddenSeat(
	van: CarBuilder.CarBuilder,
	name: string,
	place: Vector3,
	action: string
): Seat
	local seat = van:AddSeat(name, place, DARK, PROMPT_NAME, action)
	seat.Transparency = 1
	return seat
end

local function buildNose(van: CarBuilder.CarBuilder)
	van:Add("Nose", Vector3.new(4.2, 2.45, 2.9), CFrame.new(0, 1.95, -6.55), BODY)
	van:Add("Bonnet", Vector3.new(6.24, 0.16, 2.55), CFrame.new(0, 3.26, -6.75), BODY)
	-- The fan turns behind the bars, in front of the dark hole of the nose.
	van:Add("Grille", Vector3.new(2.6, 1.2, 0.04), CFrame.new(0, 2.25, -8.01), RUBBER)
	for bar = -2, 2 do
		van:Add("GrilleBar", Vector3.new(0.08, 1.2, 0.08), CFrame.new(bar * 0.6, 2.25, -8.2), PALE)
	end
	for _, side in { -1, 1 } do
		van:Add("NoseSide", Vector3.new(1, 1.7, 1.9), CFrame.new(side * 2.6, 1.7, -7.05), BODY)
		van:Add("Wing", Vector3.new(1, 0.63, 4.5), CFrame.new(side * 2.6, 2.87, -5.75), BODY)
		local lamp = van:AddRound(
			"Headlight",
			Vector3.new(0.14, 0.9, 0.9),
			CFrame.new(side * 2.3, 2.05, -8.02) * CFrame.Angles(0, math.rad(90), 0),
			LAMP
		)
		lamp.Material = Enum.Material.Neon
	end
	van:AddPoint("headlight_l", Vector3.new(-2.3, 2.05, -8.1))
	van:AddPoint("headlight_r", Vector3.new(2.3, 2.05, -8.1))
	for _, point in van.Block:GetChildren() do
		if point:IsA("Attachment") and string.find(point.Name, "headlight") then
			local light = Instance.new("SpotLight")
			light.Enabled = false
			light.Range = 60
			light.Angle = 75
			light.Brightness = 4
			-- Without it the van lights up the barn through its wall.
			light.Shadows = true
			light.Color = LAMP
			light.Face = Enum.NormalId.Front
			light.Parent = point
		end
	end
end

-- Where the front seats are: right before the cargo bay. So their backs stand at the
-- pillar behind the door, and nobody climbs over them to get in.
const SEATS_Z = -1
-- From there to the middle of the mesh of the finished seats
const SEATS_MESH_BACK = 0.225
-- The points of their hinges in the finished van. The plain one's stay shut.
const LEFT_DOOR, RIGHT_DOOR = "door_l", "door_r"

local function buildCabin(van: CarBuilder.CarBuilder)
	van:Add("Floor", Vector3.new(5.9, 0.2, 5.2), CFrame.new(0, 1, -2.5), DARK)
	van:Add("Firewall", Vector3.new(5.9, 2.2, 0.2), CFrame.new(0, 2.2, -5.1), DARK)
	for _, side in { -1, 1 } do
		van:Add("Door", Vector3.new(0.18, 2.8, 3.6), CFrame.new(side * 3.03, 2.3, -1.65), BODY)
		van:Add("Handle", Vector3.new(0.1, 0.12, 0.6), CFrame.new(side * 3.12, 3.2, -0.3), DARK)
		van:Add("Mirror", Vector3.new(0.6, 0.8, 0.16), CFrame.new(side * 3.45, 4.2, -3.9), DARK)
		local belt, roof = side * 2.98, side * 2.8
		van:AddBeam(
			"Pillar",
			Vector3.new(belt, 3.3, -5.5),
			Vector3.new(roof, 6.8, -4.4),
			0.24,
			BODY
		)
		van:AddBeam(
			"Pillar",
			Vector3.new(belt, 3.6, 0.15),
			Vector3.new(roof, 6.8, 0.15),
			0.24,
			BODY
		)
	end
	van:AddGlass(
		"Windscreen",
		Vector3.new(5.6, 3.6, 0.06),
		CFrame.new(0, 5.05, -4.95) * CFrame.Angles(math.rad(17.4), 0, 0),
		GLASS
	)

	-- What the driver sees: the dashboard with its dials, and a wheel that lies
	-- flatter than the Kettu's
	van:Add("Dashboard", Vector3.new(5.7, 0.7, 0.9), CFrame.new(0, 3.55, -4.4), DARK)
	van:Add("SwitchPanel", Vector3.new(0.9, 0.6, 0.3), CFrame.new(-0.18, 4.2, -4.66), DARK)
	van:Add("DialHood", Vector3.new(2.5, 0.86, 0.3), DIALS * CFrame.new(0, 0, -0.18), DARK)
	local wheelMiddle = CFrame.new(-1.85, 3.8, -3.6) * CFrame.Angles(math.rad(-35), 0, 0)
	for index = 1, 12 do
		van:Add(
			"SteeringWheel",
			Vector3.new(0.44, 0.1, 0.1),
			wheelMiddle * CFrame.Angles(0, 0, index * math.pi / 6) * CFrame.new(0, 0.76, 0),
			RUBBER
		)
	end
	van:Add("SteeringWheel", Vector3.new(1.45, 0.12, 0.08), wheelMiddle, RUBBER)

	van:Add("SeatBase", Vector3.new(5.6, 1, 1.7), CFrame.new(0, 1.6, SEATS_Z), TRIM)
	local function addSeat(name: string, x: number, action: string, door: string)
		local place = Vector3.new(x, 2.3, SEATS_Z)
		local seat = addHiddenSeat(van, name, place, action)
		seat:SetAttribute(VehicleSharedService.SeatAttributes.Door, door)
		local cushion = van:Add("SeatCushion", Vector3.new(1.7, 0.4, 1.7), CFrame.new(place), DARK)
		cushion.Material = Enum.Material.Leather
		local back = CFrame.new(place + Vector3.new(0, 1.1, 0.95))
		van:Add("SeatBack", Vector3.new(1.7, 2.1, 0.35), back, DARK)
	end
	addSeat(VehicleSharedService.DriverSeat, -1.85, "Drive", LEFT_DOOR)
	addSeat("MiddleSeat", 0.1, "Ride along", RIGHT_DOOR)
	addSeat("PassengerSeat", 1.9, "Ride along", RIGHT_DOOR)
end

local function buildCargoBay(van: CarBuilder.CarBuilder)
	van:Add("BayFloor", Vector3.new(5.9, 0.2, 7.9), CFrame.new(0, BAY_FLOOR - 0.1, 4), TRIM)
	van:Add("BayStep", Vector3.new(5.9, 1, 0.2), CFrame.new(0, 1.5, 0.1), TRIM)
	van:Add("Roof", Vector3.new(5.8, 0.18, 12.4), CFrame.new(0, 6.87, 1.8), BODY)
	van:Add("BackDoor", Vector3.new(6.1, 4.9, 0.18), CFrame.new(0, 4.35, 7.94), BODY)
	van:Add("DoorGap", Vector3.new(0.06, 4.9, 0.04), CFrame.new(0, 4.35, 8.04), DARK)
	for _, side in { -1, 1 } do
		local x = side * 3.03
		van:Add("Side", Vector3.new(0.18, 4.2, 7.8), CFrame.new(x, 4.7, 4.1), BODY)
		van:Add("Sill", Vector3.new(0.18, 1.7, 3.1), CFrame.new(x, 1.75, 1.75), BODY)
		van:Add("Sill", Vector3.new(0.18, 1.7, 2.05), CFrame.new(x, 1.75, 6.97), BODY)
		van:Add(
			"WheelArch",
			Vector3.new(0.75, 0.55, 2.5),
			CFrame.new(side * 2.56, 2.35, 4.64),
			DARK
		)
		van:Add(
			"TailLight",
			Vector3.new(0.3, 0.9, 0.1),
			CFrame.new(side * 2.8, 2.6, 8.04),
			TAIL_LAMP
		)
	end
	van:AddRound("PetrolCap", Vector3.new(0.06, 0.34, 0.34), CFrame.new(PETROL_CAP), DARK)
	van:AddPoint("petrol_cap", PETROL_CAP)

	van:Add(
		"Box",
		Vector3.new(1.7, BOX_HEIGHT, 1.7),
		CFrame.new(BOX_PLACE + Vector3.new(0, BOX_HEIGHT / 2, 0)),
		WOOD
	)
	local lid = BOX_PLACE + Vector3.new(0, BOX_HEIGHT + 0.1, 0)
	van:Add("BoxLid", Vector3.new(1.7, 0.2, 1.7), CFrame.new(lid), WOOD)
	local seat = addHiddenSeat(van, "CargoSeat", lid, "Sit on the box")
	seat.Size = Vector3.new(1.7, 0.2, 1.7)

	for number, place in CARGO_PLACES do
		van:AddPoint(`cargo_{number}`, place)
		van:Add(
			"CargoMark",
			Vector3.new(CARGO_SIZE, 0.04, CARGO_SIZE),
			CFrame.new(place + Vector3.new(0, 0.02, 0)),
			PALE
		)
	end
end

--[[
	Winds tape around the rim of the finished steering wheel. From the driver's seat
	only the top of the black ring is in view, and a plain ring looks the same however
	far it is turned.
]]
local function tapeWheel(van: CarBuilder.CarBuilder, wheel: BasePart, column: CFrame)
	local out = column.ZVector
	local face = CFrame.fromMatrix(column.Position, Vector3.xAxis, out:Cross(Vector3.xAxis), out)
	for _, tape in WHEEL_TAPES do
		van:AddRound(
			"WheelTape",
			Vector3.new(tape.Wide, TAPE_THICK, TAPE_THICK),
			face * CFrame.Angles(0, 0, -math.rad(tape.At)) * CFrame.new(0, RIM_RADIUS, 0),
			TAPE,
			wheel
		)
	end
end

--[[
	Puts the finished van over the hulls, the seats, the wheels' motors and the
	points of the plain one.
]]
local function dress(van: CarBuilder.CarBuilder)
	local dressed = van:DressBody({
		{ Name = "van_body", At = CFrame.identity },
		{ Name = "van_inside", At = CFrame.identity },
	})
	local outside, inside = dressed.van_body, dressed.van_inside
	-- The fan and the pedal turn around the van's own axes, as their blocks did. The
	-- knob slides and the key turns along the line that the dashboard leans.
	const fan = FinishedBody.pointOf(outside, "fan")
	van:SwapMover("fan", outside, "Fan", CFrame.new(fan.Position))
	const pedal = FinishedBody.pointOf(inside, "gas_pedal")
	van:SwapMover("gas_pedal", inside, "GasPedal", CFrame.new(pedal.Position))
	van:SwapMover("choke_knob", inside, "ChokeKnob", FinishedBody.pointOf(inside, "choke_knob"))
	van:SwapMover("key", inside, "Key", FinishedBody.pointOf(inside, "key"))
	const column = FinishedBody.pointOf(inside, "steering_wheel")
	const turning = van:HangMover(WheelRig.SteeringWheel, inside, "SteeringWheel", column)
	tapeWheel(van, turning.Part1 :: BasePart, column)
	van:HangDoor(LEFT_DOOR, outside, "DoorL", "GlassDoorL")
	van:HangDoor(RIGHT_DOOR, outside, "DoorR", "GlassDoorR")

	-- Wherever the file has the seats, so that a newer one can't move them twice
	const seats = FinishedBody.free(inside, "Seats")
	const middle = Vector3.new(seats.Position.X, seats.Position.Y, SEATS_Z + SEATS_MESH_BACK)
	van:MoveTo(seats, seats.CFrame.Rotation + middle)
	seats.Parent = inside

	-- The game draws its own dials, on a flat glass over the painted ones.
	const painted = inside:FindFirstChild("Gauges")
	const dials = van.Model:FindFirstChild("Gauges")
	if painted and dials and dials:IsA("BasePart") then
		painted.Name = "PaintedGauges"
		dials.Size = DIALS_SIZE
		van:MoveTo(dials, FinishedBody.pointOf(inside, "Gauges"))
		FinishedBody.hide({ dials })
	end
	for _, side in { "L", "R" } do
		local lamp = outside:FindFirstChild(`Headlight{side}`)
		if lamp then
			-- The name by which the switch finds them
			lamp.Name = "Headlight"
		end
	end
	const exhaust = van.Block:FindFirstChild("exhaust") :: Attachment
	exhaust.WorldPosition = FinishedBody.pointOf(outside, "exhaust").Position
	van:JoinBody(dressed)
	van:SwapWheels("van_wheel")
end

--[[
	The lamps at the back that can shine. The finished van has all three colours
	painted on one mesh, so each lamp is a thin plate over the glass, and nobody
	sees it while it is off. EngineSystem's RearLamps turns them on by these names.
]]
local function addRearLamps(van: CarBuilder.CarBuilder)
	local isFinished = van.Model:FindFirstChild("TailLights", true) ~= nil
	local back = if isFinished then FINISHED_LAMPS_BACK else PLAIN_LAMPS_BACK
	for _, side in { -1, 1 } do
		for name, place in REAR_LAMPS do
			local lamp = van:Add(
				name,
				Vector3.new(0.21, place.Height, 0.03),
				CFrame.new(side * 2.81, place.Y, back),
				if name == "RearRed" then TAIL_LAMP else LAMP
			)
			lamp.Material = Enum.Material.Neon
			lamp.Transparency = 1
		end
	end
end

--[[
	A glass over the painted heater of the finished van, on which the game draws the
	sliders, so that the red one can move. The plain van has no heater to see.
]]
local function addHeaterPanel(van: CarBuilder.CarBuilder)
	if van.Model:FindFirstChild("Dash", true) then
		FinishedBody.hide({ van:Add("HeaterPanel", HEATER_SIZE, HEATER, RUBBER) })
	end
end

-- Another one behind the windscreen, on which the game draws the frost.
local function addFrostPane(van: CarBuilder.CarBuilder)
	FinishedBody.hide({ van:Add("FrostPane", FROST_SIZE, FROST, GLASS) })
end

--[[
	Builds the Valko out of plain grey blocks, with its zero point on the
	ground under its middle and its nose towards -z.

	What a player sees of the van is in the model Body. The finished van takes its
	place as soon as its files are there. Only the wheels, the dials, the heater's
	sliders, the lamps at the back and what a cold start moves are beside it.
	docs/specs/van-body.md and docs/specs/van-cold-start.md say what its parts have
	to be like. The points for whatever sits on the van stay on the
	MassBlock: cargo_1 to cargo_4, headlight_l and headlight_r, engine, exhaust,
	petrol_cap, and the Motor6Ds of the wheels and of what a cold start moves.
]]
local function buildStandInValko(): Model
	local van = CarBuilder.new({
		Name = "Valko",
		Vehicle = VehicleCatalog.Valko,
		MassBlockSize = MASS_BLOCK_SIZE,
		ShadowParts = SHADOW_PARTS,
		HullColour = BODY,
	})
	van:AddHull("HullLow", Vector3.new(5.9, 2.2, 15.9), Vector3.new(0, 1.95, 0))
	van:AddHull("HullTop", Vector3.new(5.8, 3.85, 12.9), Vector3.new(0, 4.97, 1.55))

	buildNose(van)
	buildCabin(van)
	buildCargoBay(van)
	van:Add("Bumper", Vector3.new(6.3, 0.4, 0.4), CFrame.new(0, 1.05, -8.15), DARK)
	van:Add("Bumper", Vector3.new(6.3, 0.4, 0.4), CFrame.new(0, 1.05, 8.15), DARK)
	van:Add("Plate", Vector3.new(1.6, 0.4, 0.06), CFrame.new(0, 1.6, 8.05), PALE)

	local body = Instance.new("Model")
	body.Name = "Body"
	for _, part in van.Model:GetChildren() do
		local isBody = part:IsA("Part") and not part:IsA("Seat")
		if isBody and part ~= van.Block and not (part :: Part).CanCollide then
			part.Parent = body
		end
	end
	body.Parent = van.Model
	addEngineThings(van)

	for index in WheelRig.Slots do
		local tyre = van:AddTyre(index, WHEEL_SIZE, RUBBER)
		van:AddRound("Rim", Vector3.new(0.68, 1.36, 1.36), tyre.CFrame, PALE, tyre)
		van:AddRound("Hub", Vector3.new(0.74, 0.5, 0.5), tyre.CFrame, TRIM, tyre)
		-- They show how fast the wheel turns.
		for spoke = 0, 3 do
			van:Add(
				"RimHole",
				Vector3.new(0.7, 0.26, 0.26),
				tyre.CFrame * CFrame.Angles(spoke * math.pi / 2, 0, 0) * CFrame.new(0, 0.46, 0),
				RUBBER,
				tyre
			)
		end
	end
	if FinishedBody.has("van_body", "van_inside", "van_wheel") then
		dress(van)
	end
	addRearLamps(van)
	addHeaterPanel(van)
	addFrostPane(van)
	return van.Model
end

return buildStandInValko
