--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Headlights = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/Headlights"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

describe("Headlights", function()
	it("turns both lights of the van on and off", function()
		local van = buildStandInValko()
		local lights: { SpotLight } = {}
		for _, thing in van:GetDescendants() do
			if thing:IsA("SpotLight") then
				table.insert(lights, thing)
			end
		end
		expect(#lights).toBe(2)

		for _, isOn in { true, false } do
			Headlights.set(van, isOn)

			expect(Headlights.isOn(van)).toBe(isOn)
			for _, light in lights do
				expect(light.Enabled).toBe(isOn)
			end
		end
		van:Destroy()
	end)
end)
