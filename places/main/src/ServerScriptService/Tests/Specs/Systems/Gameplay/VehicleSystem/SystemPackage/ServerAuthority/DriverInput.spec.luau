--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DriverInput = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ServerAuthority/DriverInput"
)
const DrivingAssists = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingAssists"
)
const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)

const PEDALS = Vector3.new(1, 0, -0.5)

type Case = {
	Handbrake: boolean,
	Steering: DrivingAssists.SteeringAssist,
	Tyre: GripCatalog.Tyre,
}

local function getControls(isHandbrakeOn: boolean): DrivingAssists.Controls
	return {
		Throttle = PEDALS.X,
		Brake = PEDALS.Y,
		Steer = PEDALS.Z,
		IsHandbrakeOn = isHandbrakeOn,
		GearChange = 0,
		IsSteerOnOff = not isHandbrakeOn,
		IsPedalOnOff = isHandbrakeOn,
	}
end

describe("DriverInput", function()
	it.each({
		{ Handbrake = false, Steering = "Off", Tyre = "Summer" },
		{ Handbrake = true, Steering = "Light", Tyre = "Winter" },
		{ Handbrake = false, Steering = "Strong", Tyre = "Studded" },
	} :: { Case })(
		"brings $Steering steering help and $Tyre tyres to the server",
		function(case: Case)
			local controls = getControls(case.Handbrake)
			local settings: DrivingAssists.Settings = {
				Steering = case.Steering,
				HasAutomaticGearbox = case.Handbrake,
				HasGripHelper = not case.Handbrake,
				HasBrakeHelper = true,
			}

			local setup = DriverInput.packSetup(controls, settings, case.Tyre)
			local reading = DriverInput.toReading(PEDALS, Vector3.new(setup, 0, 0))

			expect(DriverInput.unpack(reading.Pedals, reading.Setup)).toEqual({
				Controls = controls,
				Settings = settings,
				Tyre = case.Tyre,
			})
		end
	)

	it("makes driving out of whatever a device sends", function()
		local reading =
			DriverInput.toReading(Vector3.new(999, -999, 0 / 0), Vector3.new(1e9, 0 / 0, -5))

		expect(reading.Pedals).toBe(Vector3.new(1, 0, 0))
		expect({ reading.Shifts, reading.Uprights }).toEqual({ 0, 0 })
		local wishes = DriverInput.unpack(reading.Pedals, reading.Setup)
		expect(table.find(GripCatalog.Tyres, wishes.Tyre)).never.toBe(nil)
	end)
end)
