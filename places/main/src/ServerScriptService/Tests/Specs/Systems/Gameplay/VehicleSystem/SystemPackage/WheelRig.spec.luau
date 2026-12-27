--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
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
const VehicleSim = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSim"
)
const WheelRig = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/WheelRig"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

const VALKO = VehicleCatalog.Valko
const FROM = CFrame.new(100, 50, -30) * CFrame.Angles(0, 1, 0)
-- Studs that a wheel rolls in a quarter of a turn
const QUARTER = math.pi / 2 * VALKO.Definition.WheelRadius / Units.MetresPerStud

local van: Model
local rig: WheelRig.WheelRig

local function newContacts(compression: number): { Chassis.Contact }
	local contacts: { Chassis.Contact } = {}
	for index = 1, 4 do
		contacts[index] = {
			IsTouching = true,
			Compression = compression,
			Point = Vector3.zero,
			Normal = Vector3.yAxis,
			Grip = 1,
			PeakSlip = 1,
			SlideGrip = 1,
			Drag = 0,
		}
	end
	return contacts
end

local function getWheel(slot: string): CFrame
	local block = van.PrimaryPart :: BasePart
	return (block:FindFirstChild(slot) :: Motor6D).Transform
end

local function roll(to: CFrame, steer: number, compression: number?)
	rig:Roll(VALKO.Definition, newContacts(compression or 0), FROM, to, steer)
end

describe("WheelRig.Roll", function()
	beforeEach(function()
		van = buildStandInValko()
		rig = WheelRig.new(van)
	end)

	afterEach(function()
		van:Destroy()
	end)

	it("turns every wheel as far as the car went", function()
		roll(FROM * CFrame.new(0, 0, -QUARTER), 0)

		for _, slot in WheelRig.Slots do
			-- The top of a wheel that rolls forwards goes to the front.
			local top = getWheel(slot).UpVector
			expect(top.Z).toBeCloseTo(-1, 3)
			expect(top.Y).toBeCloseTo(0, 3)
		end
	end)

	it("turns them the other way for a car that backs up", function()
		roll(FROM * CFrame.new(0, 0, QUARTER), 0)

		expect(getWheel("wheel_rl").UpVector.Z).toBeCloseTo(1, 3)
	end)

	it("steers the front wheels to the right, and leaves the rear ones", function()
		roll(FROM, 0.4)

		expect(getWheel("wheel_fl").LookVector.X).toBeCloseTo(math.sin(0.4), 3)
		expect(getWheel("wheel_fr").LookVector.X).toBeCloseTo(math.sin(0.4), 3)
		expect(getWheel("wheel_rl").LookVector.X).toBeCloseTo(0, 3)
	end)

	it("lifts a wheel as far as the ground pushes it", function()
		roll(FROM, 0, 0.056)

		expect(getWheel("wheel_fl").Position.Y).toBeCloseTo(0.056 / Units.MetresPerStud, 3)
	end)

	it("never lifts a wheel through the wing", function()
		roll(FROM, 0, 0.2)
		expect(getWheel("wheel_fl").Position.Y).toBeCloseTo(0.08 / Units.MetresPerStud, 3)
	end)

	it("doesn't roll the wheels of a car that was put somewhere else", function()
		roll(FROM * CFrame.new(0, 0, -300.3), 0)

		expect(getWheel("wheel_fl").UpVector.Y).toBeCloseTo(1, 3)
	end)

	it("needs no steering wheel that turns", function()
		expect((van.PrimaryPart :: BasePart):FindFirstChild(WheelRig.SteeringWheel)).toBeNil()
		expect(function()
			roll(FROM, 0.4)
		end).never.toThrow()
	end)
end)

describe("the steering wheel of a WheelRig", function()
	local motor: Motor6D

	-- Degrees clockwise, as the driver sees it. The motor's +Z looks at them.
	local function getTurn(): number
		local right = motor.Transform.RightVector
		return math.deg(math.atan2(-right.Y, right.X))
	end

	local function update(steer: number)
		local state = VehicleSim.newState(VALKO)
		state.Assists.Steer = steer
		rig:Update(newContacts(0), state, 1 / 60)
	end

	beforeEach(function()
		van = buildStandInValko()
		motor = Instance.new("Motor6D")
		motor.Name = WheelRig.SteeringWheel
		motor.Parent = van.PrimaryPart
		rig = WheelRig.new(van)
	end)

	afterEach(function()
		van:Destroy()
	end)

	it("goes clockwise for right, and as far the other way for left", function()
		update(1)
		local right = getTurn()
		update(-1)

		expect(right).toBeGreaterThan(120)
		expect(right).toBeLessThan(180)
		expect(getTurn()).toBeCloseTo(-right, 2)
	end)

	it("rests while the front wheels are straight", function()
		update(0.7)
		update(0)

		expect(motor.Transform:FuzzyEq(CFrame.identity, 1e-4)).toBe(true)
	end)

	it("turns for somebody who watches as it does for the driver", function()
		update(-0.6)
		local mine = getTurn()
		roll(FROM, -0.6 * VALKO.Definition.SteerAngle)

		expect(mine).toBeLessThan(-60)
		expect(getTurn()).toBeCloseTo(mine, 2)
	end)
end)
