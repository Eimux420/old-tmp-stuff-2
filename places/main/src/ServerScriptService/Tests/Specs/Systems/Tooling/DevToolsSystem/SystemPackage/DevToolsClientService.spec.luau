--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)

local function add(group: string, text: string)
	DevToolsClientService:AddButton({ Group = group, Text = text, OnTap = function() end })
end

describe("DevToolsClientService", function()
	it("puts the groups in the order of their names, and keeps the buttons as they came", function()
		add("Time", "Night")
		add("Farm", "Leave and come back")
		add("Time", "Morning")
		add("Go to", "Shop")

		local names: { string } = {}
		local times: { string } = {}
		for _, group in DevToolsClientService:GetGroups() do
			table.insert(names, group.Name)
			if group.Name == "Time" then
				for _, button in group.Buttons do
					table.insert(times, button.Text)
				end
			end
		end

		expect(names).toEqual({ "Farm", "Go to", "Time" })
		expect(times).toEqual({ "Night", "Morning" })
	end)
end)
