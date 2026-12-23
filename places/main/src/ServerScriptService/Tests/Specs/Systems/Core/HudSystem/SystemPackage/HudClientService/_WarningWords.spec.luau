--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WarningWords = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_WarningWords"
)

describe("write", function()
	it("should put what follows the first sentence below it", function()
		local written = WarningWords.write("Not enough money. It costs 140 D. You have 20 D.")
		expect(written.Main).toBe("Not enough money")
		expect(written.Rest).toBe("It costs 140 D. You have 20 D.")
	end)

	it("should leave one sentence whole", function()
		local written = WarningWords.write("One moment, please.")
		expect(written.Main).toBe("One moment, please")
		expect(written.Rest).toBeNil()
	end)

	it("should not take a number apart", function()
		expect(WarningWords.write("It weighs 2.5 kilos").Rest).toBeNil()
	end)

	it("should keep the marker pen for a few words", function()
		expect(WarningWords.write("A storm is coming").IsMarker).toBe(true)
		expect(WarningWords.write("Undo works for 10 seconds after you fit a part").IsMarker).toBe(
			false
		)
	end)
end)
