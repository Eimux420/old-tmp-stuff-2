--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const Units =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/Units")
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const WheelRig = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/WheelRig"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

const VALKO = VehicleCatalog.Valko
-- File 01, section 14.4, in metres
const LENGTH, WIDTH, HEIGHT = 4.5, 1.75, 1.95

local van: Model
local block: BasePart

local function getPoint(name: string): Vector3
	local point = block:FindFirstChild(name)
	assert(point and point:IsA("Attachment"), "The van has no point " .. name)
	return point.WorldPosition
end

describe("buildStandInValko", function()
	beforeEach(function()
		van = buildStandInValko()
		block = van.PrimaryPart :: BasePart
	end)

	it("has the size of the real van", function()
		local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
		for _, part in (van:FindFirstChild("Body") :: Model):GetDescendants() do
			-- The mirrors and the bumpers stand out from the body.
			if part:IsA("BasePart") and part.Name ~= "Mirror" and part.Name ~= "Bumper" then
				local reach = part.Size / 2
				for _, x in { -1, 1 } do
					for _, y in { -1, 1 } do
						for _, z in { -1, 1 } do
							local corner = part.CFrame * (reach * Vector3.new(x, y, z))
							low, high = low:Min(corner), high:Max(corner)
						end
					end
				end
			end
		end
		local size = (high - low) * Units.MetresPerStud

		expect(math.abs(size.X - WIDTH)).toBeLessThan(0.1)
		expect(math.abs(high.Y * Units.MetresPerStud - HEIGHT)).toBeLessThan(0.1)
		expect(math.abs(size.Z - LENGTH)).toBeLessThan(0.1)
	end)

	it.each({ "choke_knob", "key", "gas_pedal", "fan" })(
		"moves its %s along the van's own axes, outside the Body",
		function(name)
			local motor = block:FindFirstChild(name) :: Motor6D
			local part = motor.Part1 :: BasePart
			local rest = motor.C0 * motor.C1:Inverse()
			local pushed = motor.C0 * CFrame.new(0, 0, 1) * motor.C1:Inverse()

			-- Where the motor holds it is where it was built, or it would jump.
			local place = block.CFrame:ToObjectSpace(part.CFrame)
			expect((rest.Position - place.Position).Magnitude).toBeLessThan(0.01)
			expect((pushed.Position - rest.Position - Vector3.zAxis).Magnitude).toBeLessThan(0.01)
			expect(part.Parent).toBe(van)
		end
	)

	it("weighs and turns as the catalog says", function()
		local size = block.Size * Units.MetresPerStud
		local twelfth = VALKO.Definition.Mass / 12
		local inertia = Vector3.new(
			twelfth * (size.Y ^ 2 + size.Z ^ 2),
			twelfth * (size.X ^ 2 + size.Z ^ 2),
			twelfth * (size.X ^ 2 + size.Y ^ 2)
		)

		expect(math.abs(block.Mass * Units.KilogramsPerMassUnit - VALKO.Definition.Mass)).toBeLessThan(
			1
		)
		expect((inertia - VALKO.Definition.Inertia).Magnitude).toBeLessThan(5)
		expect((block.Position - VALKO.CentreOfMass).Magnitude).toBeLessThan(0.01)
	end)

	it("has three seats in the front and a box in the back", function()
		local seats: { [string]: string } = {}
		for _, child in van:GetChildren() do
			if child:IsA("Seat") then
				seats[child.Name] = child:GetAttribute("SeatAction") :: string
			end
		end

		expect(seats).toEqual({
			DriverSeat = "Drive",
			MiddleSeat = "Ride along",
			PassengerSeat = "Ride along",
			CargoSeat = "Sit on the box",
		})
	end)

	it("names the door beside each seat, and none for the box", function()
		local doors: { [string]: string } = {}
		for _, child in van:GetChildren() do
			if child:IsA("Seat") then
				doors[child.Name] = (child:GetAttribute("SeatDoor") or "none") :: string
			end
		end

		expect(doors).toEqual({
			DriverSeat = "door_l",
			MiddleSeat = "door_r",
			PassengerSeat = "door_r",
			CargoSeat = "none",
		})
	end)

	it("has four cargo places on the floor of the back, clear of each other and the box", function()
		local box = (van:FindFirstChild("CargoSeat") :: Seat).Position
		local places = {}
		for number = 1, 4 do
			places[number] = getPoint(`cargo_{number}`)
		end

		for number, place in places do
			expect(place.Z).toBeGreaterThan(box.Z + 1)
			for other = number + 1, 4 do
				expect((places[other] - place).Magnitude).toBeGreaterThan(2.1)
			end
		end
	end)

	it("has room for a big thing on each cargo place, with the floor right under it", function()
		-- 2.1 by 2.1 studs, as docs/specs/van-body.md promises, and 2 studs high
		local thing = Vector3.new(2.1, 2, 2.1)
		local parts: { BasePart } = {}
		for _, part in (van:FindFirstChild("Body") :: Model):GetDescendants() do
			if part:IsA("BasePart") and part.Name ~= "CargoMark" then
				table.insert(parts, part)
			end
		end
		-- Whether a block of this size, with its middle there, reaches into the
		-- part. No part in the cargo bay is turned.
		local function reachesInto(part: BasePart, middle: Vector3, size: Vector3): boolean
			local room = (part.Size + size) / 2 - (part.Position - middle):Abs()
			return math.min(room.X, room.Y, room.Z) > 0.01
		end

		for number = 1, 4 do
			local place = getPoint(`cargo_{number}`)
			local touched: { string } = {}
			local floors: { string } = {}
			for _, part in parts do
				if reachesInto(part, place + Vector3.new(0, 1, 0), thing) then
					table.insert(touched, part.Name)
				end
				if reachesInto(part, place - Vector3.new(0, 0.05, 0), Vector3.new(1, 0.1, 1)) then
					table.insert(floors, part.Name)
				end
			end

			expect(touched).toEqual({})
			expect(floors).toEqual({ "BayFloor" })
		end
	end)

	it("shows only what moves and the dials once the body is gone", function()
		(van:FindFirstChild("Body") :: Model):Destroy()
		local seen: { [string]: boolean } = {}
		for _, part in van:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 then
				seen[part.Name] = true
			end
		end

		expect(seen).toEqual({
			Tyre = true,
			Rim = true,
			Hub = true,
			RimHole = true,
			fan = true,
			Blade = true,
			choke_knob = true,
			ChokeRod = true,
			key = true,
			gas_pedal = true,
			Gauges = true,
		})
	end)

	it("hangs each wheel where the chassis has it", function()
		for index, slot in WheelRig.Slots do
			local motor = block:FindFirstChild(slot) :: Motor6D
			local wheel = motor.Part1 :: BasePart
			local offset = Chassis.getWheelOffset(VALKO.Definition, index) / Units.MetresPerStud

			expect((wheel.Position - (VALKO.CentreOfMass + offset)).Magnitude).toBeLessThan(0.01)
			expect(wheel.Position.Y).toBeCloseTo(wheel.Size.Y / 2, 1)
		end
	end)

	it("has a headlight on each side of its nose", function()
		local left, right = getPoint("headlight_l"), getPoint("headlight_r")

		expect(left.X).toBeLessThan(-1)
		expect(right.X).toBeCloseTo(-left.X)
		expect(left.Z).toBeLessThan(-7.5)
	end)

	it("has its petrol cap on the right side, behind the back wheel", function()
		local cap = getPoint("petrol_cap")
		local plate = (van:FindFirstChild("Body") :: Model):FindFirstChild("PetrolCap") :: BasePart

		expect((plate.Position - cap).Magnitude).toBeLessThan(0.01)
		expect(cap.X).toBeGreaterThan(3)
		expect(cap.Z).toBeGreaterThan(5)
	end)

	it("throws a shadow with its big parts and with nothing else", function()
		local throwing: { [string]: number } = {}
		for _, part in van:GetDescendants() do
			if part:IsA("BasePart") and part.CastShadow then
				throwing[part.Name] = (throwing[part.Name] or 0) + 1
			end
		end

		expect(throwing).toEqual({
			BackDoor = 1,
			Bonnet = 1,
			Door = 2,
			Nose = 1,
			Pillar = 4,
			Roof = 1,
			Side = 2,
			Tyre = 4,
		})
	end)
end)
