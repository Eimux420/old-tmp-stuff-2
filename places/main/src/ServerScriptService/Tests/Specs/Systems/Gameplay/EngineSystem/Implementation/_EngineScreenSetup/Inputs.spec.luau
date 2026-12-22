--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DrivingControls = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingControls"
)
const Inputs = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineScreenSetup/Inputs"
)

const SIDES = { "KeyCode", "Up", "Down", "Left", "Right", "Forward", "Backward" }

local function addKeys(keys: { [string]: boolean }, context: Instance)
	for _, binding in context:GetDescendants() do
		if binding:IsA("InputBinding") then
			for _, side in SIDES do
				local key = (binding :: any)[side] :: Enum.KeyCode
				if key ~= Enum.KeyCode.None then
					keys[key.Name] = true
				end
			end
		end
	end
end

describe("Inputs", function()
	it("has no key that the driving has too", function()
		local inputs = Inputs.new()
		local controls = DrivingControls.new()
		local starting: { [string]: boolean } = {}
		local driving: { [string]: boolean } = {}
		addKeys(starting, inputs.Context)
		addKeys(driving, controls._Driving)
		addKeys(driving, controls._Seated)

		local both = {}
		for key in starting do
			if driving[key] then
				table.insert(both, key)
			end
		end
		inputs.Context:Destroy()
		controls._Driving:Destroy()
		controls._Seated:Destroy()

		expect(both).toEqual({})
		expect(starting.F and driving.W).toBe(true)
	end)
end)
