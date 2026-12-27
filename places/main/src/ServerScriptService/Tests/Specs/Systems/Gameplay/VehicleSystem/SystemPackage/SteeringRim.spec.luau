--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SteeringRim = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/SteeringRim"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)

const AT = math.rad(45)

describe("SteeringRim.angleOf", function()
	it("has a hand on each side of the top", function()
		expect(math.deg(SteeringRim.angleOf("Left", 0, AT))).toBeCloseTo(-45)
		expect(math.deg(SteeringRim.angleOf("Right", 0, AT))).toBeCloseTo(45)
	end)

	it("goes along with the wheel", function()
		expect(math.deg(SteeringRim.angleOf("Left", math.rad(10), AT))).toBeCloseTo(-35)
		expect(math.deg(SteeringRim.angleOf("Right", math.rad(10), AT))).toBeCloseTo(55)
	end)

	it("keeps each hand on its own half, however far the wheel is turned", function()
		for turned = -150, 150, 5 do
			local left = math.deg(SteeringRim.angleOf("Left", math.rad(turned), AT))
			local right = math.deg(SteeringRim.angleOf("Right", math.rad(turned), AT))
			expect(left).toBeGreaterThan(-91)
			expect(left).toBeLessThan(-30)
			expect(right).toBeGreaterThan(30)
			expect(right).toBeLessThan(91)
		end
	end)
end)

describe("SteeringRim.find", function()
	it("gives nothing for a car whose steering wheel stands still", function()
		local kettu = buildStandInKettu()
		expect(SteeringRim.find(kettu)).toBeNil()
		kettu:Destroy()
	end)
end)
