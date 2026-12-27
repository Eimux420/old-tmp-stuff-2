--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const VehicleTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleTypes"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const speedometer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/speedometer"
)

const root, source = Vide.root, Vide.source

const NEUTRAL: VehicleTypes.Readings = {
	Speed = 0,
	Revs = 0.3,
	Gear = 0,
	HasHigherGear = true,
	IsEngineRunning = true,
	IsBraking = false,
	Wheels = {},
}

describe("speedometer", function()
	it("hides its display where the dials say the same, and still tells when to shift", function()
		local isShown = source(true)
		local built: any
		local destroy = root(function()
			built = speedometer({
				IsShown = isShown,
				Readings = function()
					return NEUTRAL
				end,
				LastStop = function()
					return nil
				end,
				HasTestTools = function()
					return true
				end,
				HasAutomaticGearbox = function()
					return false
				end,
			})
		end)
		expect(built.Body.Visible).toBe(true)

		isShown(false)

		expect(built.Body.Visible).toBe(false)
		expect(built.Strips.ShiftHint.Visible).toBe(true)
		expect(built.Strips.LastStop.Visible).toBe(true)
		destroy()
		built:Destroy()
	end)
end)
