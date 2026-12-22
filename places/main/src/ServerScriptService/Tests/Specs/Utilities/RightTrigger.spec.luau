--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

type RightTrigger = typeof(require("@game/ServerScriptService/Modules/Utilities/RightTrigger"))

local trigger: RightTrigger

describe("RightTrigger", function()
	beforeEach(function()
		-- It remembers who has it.
		jest.resetModules()
		trigger = require("@game/ServerScriptService/Modules/Utilities/RightTrigger")
	end)

	it("is taken until everybody who took it gave it back", function()
		trigger:Take("Van")
		trigger:Take("Work mode")

		trigger:GiveBack("Van")
		local afterOne = trigger:IsTaken()
		trigger:GiveBack("Work mode")
		local afterBoth = trigger:IsTaken()

		expect(afterOne).toBe(true)
		expect(afterBoth).toBe(false)
	end)

	it("needs giving back only once by somebody who took it twice", function()
		trigger:Take("Van")
		trigger:Take("Van")

		trigger:GiveBack("Van")

		expect(trigger:IsTaken()).toBe(false)
	end)

	it("stays with its taker when somebody else gives it back", function()
		trigger:Take("Van")

		trigger:GiveBack("Work mode")

		expect(trigger:IsTaken()).toBe(true)
	end)
end)
