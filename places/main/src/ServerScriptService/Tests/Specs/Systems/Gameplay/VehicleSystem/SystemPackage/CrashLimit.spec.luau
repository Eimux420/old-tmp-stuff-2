--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CrashLimit = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CrashLimit"
)

const DT = 1 / 60
const THROWN = Vector3.new(20, 15, -3)
const ROLLING = Vector3.new(-3, 2, 5)
const FLAT: CrashLimit.Ground = { Normal = Vector3.yAxis, Lift = 1 }

local function newBody(velocity: Vector3, spin: Vector3, rotation: CFrame?): CrashLimit.Body
	return { Rotation = rotation or CFrame.identity, Velocity = velocity, Spin = spin }
end

const LEVEL = newBody(Vector3.new(50, 0, 0), Vector3.zero)

local function crash(before: CrashLimit.Body): CrashLimit.State
	local state = CrashLimit.newState()
	CrashLimit.step(state, false, before, DT)
	expect(CrashLimit.step(state, true, before, DT)).toBe(true)
	return state
end

describe("CrashLimit", function()
	it("sees a crash only while another car touches, and for a second after", function()
		local state = CrashLimit.newState()
		expect(CrashLimit.step(state, false, newBody(THROWN, ROLLING), DT)).toBe(false)
		for _ = 1, 120 do
			expect(CrashLimit.step(state, true, LEVEL, DT)).toBe(true)
		end
		expect(CrashLimit.step(state, false, LEVEL, 0.9)).toBe(true)
		expect(CrashLimit.step(state, false, LEVEL, 0.2)).toBe(false)
	end)

	it("holds down what throws and rolls a car, and nothing else", function()
		local velocity, spin = CrashLimit.limit(crash(LEVEL), newBody(THROWN, ROLLING), FLAT)
		expect(velocity.Y).toBeCloseTo(4)
		expect(velocity.X).toBeCloseTo(THROWN.X)
		expect(velocity.Z).toBeCloseTo(THROWN.Z)
		expect(spin.X).toBeCloseTo(-1.2)
		expect(spin.Y).toBeCloseTo(ROLLING.Y)
		expect(spin.Z).toBeCloseTo(1.2)
	end)

	it("lets a car fall as fast as it falls", function()
		local falling = Vector3.new(0, -30, 0)
		local velocity = CrashLimit.limit(crash(LEVEL), newBody(falling, Vector3.zero), FLAT)
		expect(velocity.Y).toBeCloseTo(-30)
	end)

	it("lets a car go on up a hill as fast as before the crash, and no faster", function()
		local state = crash(newBody(Vector3.new(80, 9, 0), Vector3.zero))
		local velocity = CrashLimit.limit(state, newBody(THROWN, Vector3.zero), FLAT)
		expect(velocity.Y).toBeCloseTo(9)
	end)

	it("doesn't lift a car higher off the ground than a bump", function()
		local high: CrashLimit.Ground = { Normal = Vector3.yAxis, Lift = 3 }
		local velocity = CrashLimit.limit(crash(LEVEL), newBody(THROWN, Vector3.zero), high)
		expect(velocity.Y).toBeCloseTo(0)
	end)

	it("doesn't lean a car over further, but lets it come back", function()
		local leaning = CFrame.Angles(0, 0, 0.5)
		local over, back = Vector3.new(0, 1, 1), Vector3.new(0, 1, -1)
		local state = crash(LEVEL)
		local _, spin = CrashLimit.limit(state, newBody(Vector3.zero, over, leaning), FLAT)
		expect(spin.Z).toBeCloseTo(0)
		expect(spin.Y).toBeCloseTo(1)
		_, spin = CrashLimit.limit(state, newBody(Vector3.zero, back, leaning), FLAT)
		expect(spin.Z).toBeCloseTo(-1)
	end)

	it("leans a car from the ground under it, not from level", function()
		local leaning = CFrame.Angles(0, 0, 0.5)
		local slope: CrashLimit.Ground = { Normal = leaning.UpVector, Lift = 1 }
		local over = newBody(Vector3.zero, Vector3.new(0, 0, 1), leaning)
		local _, spin = CrashLimit.limit(crash(LEVEL), over, slope)
		expect(spin.Z).toBeCloseTo(1)
	end)
end)
