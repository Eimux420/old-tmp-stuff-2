--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

type Service =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveConfigServerService"
	))

local live: Service
local heard: { string }

-- A page as Roblox hands it over: a change shows only after Refresh.
local function newPage(first: { [string]: any })
	local shown = first
	local coming = first
	local onUpdate: () -> ()
	return {
		Snapshot = {
			GetValue = function(_self: any, key: string): any
				return shown[key]
			end,
			Refresh = function()
				shown = coming
			end,
			UpdateAvailable = {
				Connect = function(_self: any, listener: () -> ())
					onUpdate = listener
				end,
			},
		},
		Change = function(new: { [string]: any })
			coming = new
			onUpdate()
		end,
	}
end

describe("LiveConfigServerService", function()
	beforeEach(function()
		-- The service remembers its values.
		jest.resetModules()
		live = require(
			"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveConfigServerService"
		)
		heard = {}
		live.Changed:Connect(function(name: string)
			table.insert(heard, name)
		end)
	end)

	it("has the usual values until the page is there", function()
		expect(live:IsOn("SaveWritesEnabled")).toBe(true)
		expect(live:GetNumber("ColdPercent")).toBe(100)
	end)

	it("takes the page, and tells only what is different", function()
		local page = newPage({ ColdPercent = 50, HungerPercent = 100 })

		live:FollowAsync(function()
			return page.Snapshot
		end)

		expect(live:GetNumber("ColdPercent")).toBe(50)
		expect(heard).toEqual({ "ColdPercent" })
	end)

	it("follows a change of the page while the game runs", function()
		local page = newPage({})
		live:FollowAsync(function()
			return page.Snapshot
		end)

		page.Change({ SaveWritesEnabled = false })
		expect(live:IsOn("SaveWritesEnabled")).toBe(false)
		page.Change({})

		expect(live:IsOn("SaveWritesEnabled")).toBe(true)
		expect(heard).toEqual({ "SaveWritesEnabled", "SaveWritesEnabled" })
	end)

	it("turns down a name that is not on the list", function()
		expect(function()
			live:GetNumber("ColdPercnt")
		end).toThrow("there is no live setting ColdPercnt")
	end)
end)
