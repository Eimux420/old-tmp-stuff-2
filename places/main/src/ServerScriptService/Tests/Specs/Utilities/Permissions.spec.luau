--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

type Permissions = typeof(require("@game/ServerScriptService/Modules/Utilities/Permissions"))

const SOMEBODY: Player = { UserId = 7 } :: any
const STRANGER: Player = { UserId = 8 } :: any

local permissions: Permissions

describe("Permissions", function()
	beforeEach(function()
		-- It remembers its rule.
		jest.resetModules()
		permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
	end)

	it("lets everybody do everything while there is no rule", function()
		expect(permissions:May(SOMEBODY, "Use", "7")).toBe(true)
		expect(permissions:May(STRANGER, "Fit", "7")).toBe(true)
		expect(permissions:May(STRANGER, "Loosen", "7")).toBe(true)
	end)

	it("asks the rule once there is one", function()
		permissions:SetRule(function(player, action, farmId)
			return action ~= "Loosen" or farmId == tostring(player.UserId)
		end)

		expect(permissions:May(SOMEBODY, "Loosen", "7")).toBe(true)
		expect(permissions:May(STRANGER, "Loosen", "7")).toBe(false)
		expect(permissions:May(STRANGER, "Fit", "7")).toBe(true)
	end)

	it("says why not, in the words of the rule", function()
		permissions:SetRule(function()
			return false, "The owner is asleep"
		end)

		local isAllowed, why = permissions:May(STRANGER, "Fit", "7")

		expect(isAllowed).toBe(false)
		expect(why).toBe("The owner is asleep")
	end)

	it("lets everybody use what belongs to no farm", function()
		permissions:SetRule(function()
			return false
		end)

		expect(permissions:May(STRANGER, "Loosen", nil)).toBe(true)
	end)
end)
