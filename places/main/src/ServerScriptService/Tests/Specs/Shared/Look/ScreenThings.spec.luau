--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")

describe("ScreenThings.find", function()
	it("has a thing only while the player sees it", function()
		local screen = Instance.new("ScreenGui")
		local row = Instance.new("Frame")
		local thing = Instance.new("Frame")
		thing.Parent = row
		row.Parent = screen
		local function count(): number
			return #ScreenThings.find({ "Card" }, screen)
		end
		ScreenThings.add("Card", thing)
		expect(count()).toBe(1)
		row.Visible = false
		expect(count()).toBe(0)
		row.Visible = true
		screen.Enabled = false
		expect(count()).toBe(0)
		screen.Enabled = true
		expect(count()).toBe(1)
		thing:Destroy()
		expect(count()).toBe(0)
		screen:Destroy()
	end)
end)
