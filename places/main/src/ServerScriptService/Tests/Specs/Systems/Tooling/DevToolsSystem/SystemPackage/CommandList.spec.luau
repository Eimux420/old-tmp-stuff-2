--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const CommandList = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/CommandList"
)

const developer = {} :: any
const guest = {} :: any

local function newList(): CommandList.CommandList
	return CommandList.new(function(player: Player)
		return player == developer
	end)
end

describe("CommandList", function()
	it("hands a developer's command to the system that owns it", function()
		const list = newList()
		const onHour, onOther = jest.fn(), jest.fn()
		list:On("Hour", onHour)
		list:On("Other", onOther)

		list:Receive(developer, "Hour", "7")

		expect(onHour).toHaveBeenCalledTimes(1)
		expect(onHour).toHaveBeenCalledWith(developer, "7")
		expect(onOther).toHaveBeenCalledTimes(0)
	end)

	it("does nothing for anybody else", function()
		const list = newList()
		const onHour = jest.fn()
		list:On("Hour", onHour)

		list:Receive(guest, "Hour", "7")

		expect(onHour).toHaveBeenCalledTimes(0)
	end)

	it("hears anybody where a system says so", function()
		const list = newList()
		const onReport = jest.fn()
		list:OnFromAnybody("Report", onReport)

		list:Receive(guest, "Report", nil)

		expect(onReport).toHaveBeenCalledTimes(1)
	end)

	it("ignores a command that nobody owns", function()
		expect(function()
			newList():Receive(developer, "Nothing", nil)
		end).never.toThrow()
	end)

	it("lets only one system own a command", function()
		const list = newList()
		list:On("Hour", function() end)

		expect(function()
			list:OnFromAnybody("Hour", function() end)
		end).toThrow("Hour")
	end)
end)
