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
				local prompt = child:FindFirstChildOfClass("ProximityPrompt") :: ProximityPrompt
				seats[child.Name] = prompt.ActionText
			end
		end

		expect(seats).toEqual({
			DriverSeat = "Drive",
			MiddleSeat = "Ride along",
			PassengerSeat = "Ride along",
			CargoSeat = "Sit on the box",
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
				expect((places[other] - place).Magnitude).toBeGreaterThan(2.4)
			end
		end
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
