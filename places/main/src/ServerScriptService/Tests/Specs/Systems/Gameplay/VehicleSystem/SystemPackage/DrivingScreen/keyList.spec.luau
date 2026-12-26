--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Vide = require("@game/ReplicatedStorage/Packages/vide")
const keyList = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/keyList"
)

const root, source = Vide.root, Vide.source

describe("keyList", function()
	it("tells the keys of driving, and none that stands on a button", function()
		local hasGearKeys = source(false)
		local built: any
		local destroy = root(function()
			built = keyList({
				HasGearKeys = hasGearKeys,
				HasSetup = function()
					return false
				end,
			})
		end)
		local words = built.Words
		for _, taught in { "gas", "brake", "steer", "handbrake" } do
			expect(words.Text).toContain(taught)
		end
		for _, shown in { "view", "get out", "unstuck", "engine", "lights", "gears" } do
			expect(words.Text).never.toContain(shown)
		end

		hasGearKeys(true)

		expect(words.Text).toContain("gears")
		destroy()
		built:Destroy()
	end)
end)
