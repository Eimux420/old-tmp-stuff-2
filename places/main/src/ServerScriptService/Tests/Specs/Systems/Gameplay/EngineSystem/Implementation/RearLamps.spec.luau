--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const Headlights = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/Headlights"
)
const RearLamps = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/RearLamps"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

const NOTHING, BRAKING, REVERSING = 0, 1, 2

local van: Model

local function lampsOf(name: string): { BasePart }
	local lamps: { BasePart } = {}
	for _, part in van:GetDescendants() do
		if part:IsA("BasePart") and part.Name == name then
			table.insert(lamps, part)
		end
	end
	return lamps
end

-- How bright the darkest lamp of this name is, from 0 (off) to 3 (white)
local function glowOf(name: string): number
	local least = 3
	for _, lamp in lampsOf(name) do
		local colour = lamp.Color
		local glow = if lamp.Transparency < 1 then colour.R + colour.G + colour.B else 0
		least = math.min(least, glow)
	end
	return least
end

describe("RearLamps", function()
	beforeEach(function()
		van = buildStandInValko()
	end)

	afterEach(function()
		van:Destroy()
	end)

	it("has a red and a white lamp on each side of the van, dark at first", function()
		for _, name in { "RearRed", "RearWhite" } do
			local lamps = lampsOf(name)

			expect(#lamps).toBe(2)
			expect(lamps[1].Position.X).toBeCloseTo(-lamps[2].Position.X)
			expect(glowOf(name)).toBe(0)
		end
	end)

	it("shines red as long as the headlights are on", function()
		Headlights.set(van, true)
		expect(glowOf("RearRed")).toBeGreaterThan(0)
		expect(glowOf("RearWhite")).toBe(0)

		Headlights.set(van, false)
		expect(glowOf("RearRed")).toBe(0)
	end)

	it("shines brighter while the van brakes, and goes back to what it was", function()
		Headlights.set(van, true)
		local tail = glowOf("RearRed")

		RearLamps.set(van, BRAKING)
		expect(glowOf("RearRed")).toBeGreaterThan(tail)

		RearLamps.set(van, NOTHING)
		expect(glowOf("RearRed")).toBe(tail)
	end)

	it("shows that the van brakes with its headlights off, too", function()
		RearLamps.set(van, BRAKING)
		expect(glowOf("RearRed")).toBeGreaterThan(0)

		RearLamps.set(van, NOTHING)
		expect(glowOf("RearRed")).toBe(0)
	end)

	it("shines white beside the red while the van backs up", function()
		Headlights.set(van, true)
		local tail = glowOf("RearRed")

		RearLamps.set(van, REVERSING)
		expect(glowOf("RearWhite")).toBeGreaterThan(2)
		expect(glowOf("RearRed")).toBe(tail)

		RearLamps.set(van, BRAKING)
		expect(glowOf("RearWhite")).toBe(0)
	end)

	it.each({ -1, 0.5, 3, 0 / 0, math.huge })("changes nothing for %s", function(value: number)
		RearLamps.set(van, BRAKING)
		local before = glowOf("RearRed")

		RearLamps.set(van, value)

		expect(glowOf("RearRed")).toBe(before)
		expect(glowOf("RearWhite")).toBe(0)
	end)

	it.each({
		{ Brake = 0, Gear = 1, Doing = NOTHING },
		{ Brake = 0, Gear = 0, Doing = NOTHING },
		{ Brake = 0.6, Gear = 1, Doing = BRAKING },
		{ Brake = 0, Gear = -1, Doing = REVERSING },
		{ Brake = 0.6, Gear = -1, Doing = BRAKING },
	})("says $Doing for brake $Brake in gear $Gear", function(row)
		expect(RearLamps.read(row.Brake, row.Gear)).toBe(row.Doing)
	end)
end)

describe("the lamps of the finished van", function()
	it("lie just outside the painted glass, and nowhere over its edge", function()
		local takeAway = FinishedModels.put({ "van_body", "van_inside", "van_wheel" })
		van = buildStandInValko()
		takeAway()
		local glass = van:FindFirstChild("TailLights", true) :: BasePart
		local lamps = lampsOf("RearRed")
		table.move(lampsOf("RearWhite"), 1, 2, 3, lamps)

		expect(#lamps).toBe(4)
		for _, lamp in lamps do
			local offset = lamp.Position - glass.Position
			local room = (glass.Size - lamp.Size) / 2 - offset:Abs()
			expect(math.min(room.X, room.Y)).toBeGreaterThan(0)
			local out = offset.Z + (lamp.Size.Z - glass.Size.Z) / 2
			expect(out).toBeGreaterThan(0.01)
			expect(out).toBeLessThan(0.05)
		end
		van:Destroy()
	end)
end)
