--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RadioLine =
	require("@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/RadioLine")

describe("RadioLine", function()
	it("reads the air out in words", function()
		expect(RadioLine.write(-18.2, 7)).toBe("Minus 18 this morning in Frostvik.")
		expect(RadioLine.write(21.6, 7)).toBe("Plus 22 this morning in Frostvik.")
		expect(RadioLine.write(-0.4, 7)).toBe("Zero degrees this morning in Frostvik.")
	end)

	it.each({
		{ hour = 3.9, time = "tonight" },
		{ hour = 4, time = "this morning" },
		{ hour = 12, time = "this afternoon" },
		{ hour = 18, time = "this evening" },
		{ hour = 22, time = "tonight" },
	})("says $time at $hour", function(row: { hour: number, time: string })
		expect(RadioLine.write(-5, row.hour)).toBe(`Minus 5 {row.time} in Frostvik.`)
	end)
end)
