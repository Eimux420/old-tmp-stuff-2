--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CarDoors = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarDoors"
)
const Data = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels/Data") :: any
const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const KettuPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/KettuPlaces"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const WheelRig = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/WheelRig"
)
const buildEngine = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildEngine"
)
const buildKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildKettu"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

const BUILT_IN = { "axle", "brakes_r", "rack", "heater", "dash", "door_l", "windscreen" }

local takeAway: () -> ()
local made: { Instance } = {}

beforeEach(function()
	takeAway = FinishedModels.put()
end)

afterEach(function()
	takeAway()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function keep<T>(model: T & Model): T
	table.insert(made, model)
	return model
end

-- Where the model maker has the middle of a mesh, with its zero point at at.
local function middleOf(name: string, mesh: string, at: CFrame): Vector3
	local middle = Data.models[name].meshes[mesh].middle
	return at * Vector3.new(middle[1], middle[2], middle[3])
end

local function find(model: Instance, name: string): BasePart
	local piece = model:FindFirstChild(name, true)
	assert(piece and piece:IsA("BasePart"), `there is no {name}`)
	return piece
end

-- The plain pieces that a player still sees
local function plainInSight(model: Model): { string }
	local names: { string } = {}
	for _, piece in model:GetDescendants() do
		if piece:IsA("Part") and piece.Transparency < 1 then
			table.insert(names, piece.Name)
		end
	end
	table.sort(names)
	return names
end

-- The meshes that are not in one piece with the main part of the model
local function looseMeshes(model: Model): { string }
	model.Parent = workspace
	local root = model.PrimaryPart :: BasePart
	local held: { [BasePart]: boolean? } = {}
	for _, piece in root:GetConnectedParts(true) :: { any } do
		held[piece] = true
	end
	local loose: { string } = {}
	for _, piece in model:GetDescendants() do
		if piece:IsA("MeshPart") and not held[piece] and not piece.Anchored then
			table.insert(loose, piece.Name)
		end
	end
	return loose
end

describe("the finished van", function()
	it("takes the place of every grey block, in one piece with the van", function()
		local van = keep(buildStandInValko())
		local body = van:FindFirstChild("Body") :: Model
		local place = find(body, "DoorL").Position - van:GetPivot().Position

		expect(plainInSight(van)).toEqual(table.create(7, "WheelTape"))
		expect(place:FuzzyEq(middleOf("van_body", "DoorL", CFrame.identity), 1e-2)).toBe(true)
		expect(looseMeshes(van)).toEqual({})
	end)

	it("keeps its seats, cargo places and lamps", function()
		local van = keep(buildStandInValko())
		local block = van.PrimaryPart :: BasePart
		for _, seat in
			{ VehicleSharedService.DriverSeat, "MiddleSeat", "PassengerSeat", "CargoSeat" }
		do
			expect(find(van, seat):IsA("Seat")).toBe(true)
		end
		for _, name in { "cargo_1", "cargo_4", "engine", "exhaust", "headlight_l", "headlight_r" } do
			local point = van:FindFirstChild(name, true)
			expect(point and point.Parent).toBe(block)
		end
		local lamps = 0
		for _, piece in van:GetDescendants() do
			if piece:IsA("MeshPart") and piece.Name == "Headlight" then
				lamps += 1
			end
		end
		expect(lamps).toBe(2)
	end)

	it("moves each finished mover from where it rests", function()
		local van = keep(buildStandInValko())
		local block = van.PrimaryPart :: BasePart
		local meshes: { [string]: { string } } = {
			fan = { "van_body", "Fan" },
			choke_knob = { "van_inside", "ChokeKnob" },
			key = { "van_inside", "Key" },
			gas_pedal = { "van_inside", "GasPedal" },
			steering_wheel = { "van_inside", "SteeringWheel" },
		}
		for name, mesh in meshes do
			local motor = block:FindFirstChild(name) :: Motor6D
			local piece = motor.Part1 :: BasePart
			local rest = block.CFrame * motor.C0 * motor.C1:Inverse()
			expect(piece.Name).toBe(mesh[2])
			expect(rest:FuzzyEq(piece.CFrame, 1e-3)).toBe(true)
			local wanted = middleOf(mesh[1], mesh[2], CFrame.identity)
			expect(rest.Position:FuzzyEq(wanted, 1e-2)).toBe(true)
		end
		-- The knob comes out up the slope of the dashboard, towards the driver.
		local out = (block.CFrame * (block:FindFirstChild("choke_knob") :: Motor6D).C0):VectorToWorldSpace(
			Vector3.zAxis
		)
		expect(out:FuzzyEq(Vector3.new(0, 0.4187, 0.9081), 1e-2)).toBe(true)
	end)

	it("turns its steering wheel on a column that points at the driver", function()
		local van = keep(buildStandInValko())
		local block = van.PrimaryPart :: BasePart
		local motor = block:FindFirstChild(WheelRig.SteeringWheel) :: Motor6D
		local column = (block.CFrame * motor.C0):VectorToWorldSpace(Vector3.zAxis)

		expect(column:FuzzyEq(Vector3.new(0, 0.766, 0.6428), 1e-2)).toBe(true)
		expect(motor.C1.Position.Magnitude).toBeLessThan(0.01)
	end)

	it(
		"shows tape on its steering wheel to a driver who looks ahead, however it is turned",
		function()
			local van = keep(buildStandInValko())
			van.Parent = workspace
			local block = van.PrimaryPart :: BasePart
			local motor = block:FindFirstChild(WheelRig.SteeringWheel) :: Motor6D
			local column = block.CFrame * motor.C0
			local eyes = van:GetPivot() * CFrame.new(VehicleCatalog.Valko.EyePoint)
			-- Half of the 75 degrees that the driver sees from the top to the bottom
			local edge = math.tan(math.rad(75 / 2))
			local tapes: { Vector3 } = {}
			for _, part in (motor.Part1 :: BasePart):GetConnectedParts(false) :: { any } do
				if part.Name == "WheelTape" then
					table.insert(tapes, column:PointToObjectSpace(part.Position))
				end
			end

			expect(#tapes).toBe(7)
			for turned = -150, 150, 5 do
				local seen = 0
				for _, place in tapes do
					local now = column * CFrame.Angles(0, 0, math.rad(turned)) * place
					local view = eyes:PointToObjectSpace(now)
					if view.Z < 0 and math.abs(view.Y / view.Z) < edge then
						seen += 1
					end
				end
				expect(seen).toBeGreaterThan(0)
			end
		end
	)

	it.each({
		{ Seat = "DriverSeat", Side = -1, Door = "DoorL", Glass = "GlassDoorL" },
		{ Seat = "PassengerSeat", Side = 1, Door = "DoorR", Glass = "GlassDoorR" },
	})("swings its $Door outwards, with the glass", function(front)
		local van = keep(buildStandInValko())
		van.Parent = workspace
		local block = van.PrimaryPart :: BasePart
		local door = CarDoors.find(find(van, front.Seat) :: Seat, block) :: Motor6D
		local leaf = door.Part1 :: BasePart
		local function placeNow(): CFrame
			return block.CFrame * door.C0 * CarDoors.getSwing(door) * door.C1:Inverse()
		end

		expect(leaf.Name).toBe(front.Door)
		expect(placeNow():FuzzyEq(leaf.CFrame, 1e-3)).toBe(true)
		-- The list has the glass itself too.
		local together = find(van, front.Glass):GetConnectedParts(false)
		expect(#together).toBe(2)
		expect(together).toContain(leaf)
		expect(door:HasTag(CarDoors.Tag)).toBe(true)

		door:SetAttribute(CarDoors.OpenAttribute, true)
		local open = placeNow().Position
		expect((open.X - leaf.Position.X) * front.Side).toBeGreaterThan(1)
		-- It turns on its front edge, so its middle stays as far from there.
		local hinges = Vector3.new(3.09 * front.Side, open.Y, -3.16)
		expect((open - hinges).Magnitude).toBeCloseTo((leaf.Position - hinges).Magnitude, 2)
	end)

	it("has its front seats at the pillar behind the door, clear of the box", function()
		local van = keep(buildStandInValko())
		local seats, box = find(van, "Seats"), find(van, "Cargo")
		local window = find(van, "GlassDoorL")
		local function rearOf(piece: BasePart): number
			return piece.Position.Z + piece.Size.Z / 2
		end

		expect(rearOf(seats)).toBeGreaterThan(rearOf(window))
		expect(rearOf(seats)).toBeLessThan(box.Position.Z - box.Size.Z / 2)
		-- Whoever sits there sits on the cushion, as the model maker has it.
		local cushion = middleOf("van_inside", "Seats", CFrame.identity)
		local driver = find(van, VehicleSharedService.DriverSeat).Position
		expect(seats.Position.X).toBeCloseTo(cushion.X, 2)
		expect(seats.Position.Y).toBeCloseTo(cushion.Y, 2)
		expect(driver.Z - seats.Position.Z).toBeCloseTo(-0.225, 2)
	end)

	it("has the game's dials over the painted gauges, facing the driver", function()
		local van = keep(buildStandInValko())
		local dials = find(van, "Gauges")
		local away = -dials.CFrame.LookVector

		expect(dials:IsA("Part")).toBe(true)
		expect(dials.Position:FuzzyEq(Vector3.new(-1.85, 4.2629, -4.3166), 1e-2)).toBe(true)
		expect(away:FuzzyEq(Vector3.new(0, 0.4187, 0.9081), 1e-2)).toBe(true)
	end)
end)

describe("the finished wheels of a driving car", function()
	it.each({ "Valko", "Kettu" })("sit where the plain ones were on the %s", function(name)
		local car = keep(if name == "Valko" then buildStandInValko() else buildStandInKettu())
		local block = car.PrimaryPart :: BasePart
		local wheels = 0
		for _, slot in WheelRig.Slots do
			local motor = block:FindFirstChild(slot) :: Motor6D
			local rim = motor.Part1 :: BasePart
			local hub = block.CFrame * motor.C0
			local wheel = rim.Parent :: Model
			wheels += 1
			expect(rim.Name).toBe("Rim")
			expect(find(wheel, "Tyre").Position:FuzzyEq(hub.Position, 1e-2)).toBe(true)
			-- The rim is on the outer side.
			local outwards = math.sign(hub.Position.X)
			expect((rim.Position.X - hub.Position.X) * outwards).toBeGreaterThan(0)
			expect((hub * motor.C1:Inverse()):FuzzyEq(rim.CFrame, 1e-3)).toBe(true)
		end
		expect(wheels).toBe(4)
	end)
end)

describe("the finished Kettu", function()
	it("has its places as the model maker has them", function()
		local wrong = {}
		for slotId, place in KettuPlaces.Places do
			local slot = Data.slots[slotId]
			local at = Vector3.new(slot.at[1], slot.at[2], slot.at[3])
			if
				place == nil
				or place.Model ~= slot.model
				or not place.At.Position:FuzzyEq(at, 1e-3)
			then
				table.insert(wrong, slotId)
			end
		end

		expect(wrong).toEqual({})
	end)

	it("takes the place of the driving test's blocks and wears its paint", function()
		local paint = Color3.fromRGB(20, 120, 60)
		local car = keep(buildStandInKettu(paint))

		expect(plainInSight(car)).toEqual({})
		expect(looseMeshes(car)).toEqual({})
		expect(find(car, "Shell").Color).toEqual(paint)
		expect(car:FindFirstChild("Cracks", true)).toBeNil()
	end)

	it("covers the blocks in the barn, which still collide", function()
		local car = keep(buildKettu.build(CFrame.identity, BUILT_IN, true))
		local at = buildKettu.rootAt(CFrame.identity, true)

		expect(plainInSight(car)).toEqual({ "Lamp", "Lamp", "Lamp", "Lamp" })
		expect(find(car, "Shell").Position:FuzzyEq(middleOf("kettu_shell", "Shell", at), 1e-2)).toBe(
			true
		)
		expect(find(car, "Roof").CanCollide).toBe(true)
		-- It is the farm's own, with the hole of the icicle.
		expect(find(car, "Cracks").Transparency).toBeLessThan(1)
		expect(looseMeshes(car)).toEqual({})
	end)

	it("hangs its left door on the hinge of the plain one", function()
		local car = keep(buildKettu.build(CFrame.identity, BUILT_IN, false))
		car.Parent = workspace
		local hinge = find(car, buildKettu.Door):FindFirstChild("Hinge") :: Weld
		local finished = (car:FindFirstChild("door_l") :: Model).PrimaryPart :: BasePart

		expect(
			finished.Position:FuzzyEq(middleOf("door_l", "Door", CFrame.new(-2.8, 2, -1.97)), 1e-2)
		).toBe(true)
		expect(table.find(finished:GetConnectedParts(false) :: { any }, hinge.Part1)).never.toBeNil()
		local plain = hinge.Part1 :: BasePart
		local shut = (hinge.Part0 :: BasePart).CFrame * hinge.C0 * hinge.C1:Inverse()
		expect(shut:FuzzyEq(plain.CFrame, 1e-3)).toBe(true)
	end)

	it("has the finished stand and block for the engine, with the same slots", function()
		local folder = Instance.new("Folder")
		table.insert(made, folder)
		local stand = buildEngine.build(folder, CFrame.identity)

		expect(plainInSight(stand)).toEqual({})
		local head = (stand.PrimaryPart :: BasePart):FindFirstChild("head") :: Attachment
		local block = middleOf("block_1300", "Crank", CFrame.new(0, 2.65, 0))
		expect(
			(find(stand:FindFirstChild("block_1300") :: Model, "Crank").Position):FuzzyEq(
				block,
				1e-2
			)
		).toBe(true)
		expect(head.WorldPosition.Y).toBeGreaterThan(2.65)
	end)
end)
