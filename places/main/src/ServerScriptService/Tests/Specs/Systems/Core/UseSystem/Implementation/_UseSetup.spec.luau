--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const SpeedRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/SpeedRules")

type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
))

const Material = Enum.Material

local service: Service

beforeEach(function()
	jest.resetModules()
	service = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
	)
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/Implementation/_UseSetup"):Init()
end)

describe("The speeds of the game", function()
	it("are 12 studs a second, 18 running and 10 on ice", function()
		local speeds = service:GetSpeeds()
		local free = SpeedRules.join({})

		expect(SpeedRules.speed(speeds, false, false, free)).toBeCloseTo(12)
		expect(SpeedRules.speed(speeds, true, false, free)).toBeCloseTo(18)
		expect(SpeedRules.speed(speeds, false, true, free)).toBeCloseTo(10)
	end)

	it("are lower with a wheel in both hands, and full with a small part", function()
		local speeds = service:GetSpeeds()
		local wheel = assert(Parts.Types.wheel_steel, "no steel wheel").Mass

		expect(SpeedRules.slowDownOf(speeds, wheel)).toEqual({
			Factor = 0.8,
			NoRun = true,
			NoJump = true,
		})
		expect(SpeedRules.slowDownOf(speeds, 1)).toBeNil()
	end)

	it("are lower still with something for two people", function()
		local speeds = service:GetSpeeds()
		for _, row in { { 4.9, 1 }, { 5, 0.8 }, { 24.9, 0.8 }, { 25, 0.7 }, { 200, 0.7 } } do
			local slowDown = SpeedRules.slowDownOf(speeds, row[1])
			expect(if slowDown then slowDown.Factor else 1).toBe(row[2])
		end
	end)
end)

describe("What is ice", function()
	it("is the bare lake, and not the packed snow of a road", function()
		expect(service:IsIce(Material.Ice, nil)).toBe(true)
		expect(service:IsIce(Material.Glacier, nil)).toBe(false)
		expect(service:IsIce(Material.Asphalt, nil)).toBe(false)
	end)

	it("goes by the name a floor gives itself", function()
		expect(service:IsIce(Material.Glacier, "Ice")).toBe(true)
		expect(service:IsIce(Material.Ice, "FreshSnow")).toBe(false)
	end)
end)
