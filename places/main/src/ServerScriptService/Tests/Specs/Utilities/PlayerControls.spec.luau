--!strict

const GuiService = game:GetService("GuiService")
const ProximityPromptService = game:GetService("ProximityPromptService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PlayerControls = require("@game/ServerScriptService/Modules/Utilities/PlayerControls")

describe("PlayerControls", function()
	afterEach(function()
		PlayerControls:GiveBack("Seat")
		PlayerControls:GiveBack("Work")
	end)

	it("takes only what was asked for", function()
		ProximityPromptService.Enabled = true

		PlayerControls:Borrow("Seat", { "Thumbstick" })

		expect(GuiService.TouchControlsEnabled).toBe(false)
		expect(ProximityPromptService.Enabled).toBe(true)
	end)

	it("puts everything back the way Roblox has it", function()
		PlayerControls:Borrow("Seat", { "Thumbstick", "SeatButtons" })
		expect(ProximityPromptService.Enabled).toBe(false)

		PlayerControls:GiveBack("Seat")

		expect(GuiService.TouchControlsEnabled).toBe(true)
		expect(ProximityPromptService.Enabled).toBe(true)
	end)

	it("waits for the last one who has it", function()
		PlayerControls:Borrow("Seat", { "SeatButtons" })
		PlayerControls:Borrow("Work", { "SeatButtons" })

		PlayerControls:GiveBack("Seat")
		expect(ProximityPromptService.Enabled).toBe(false)

		PlayerControls:GiveBack("Work")
		expect(ProximityPromptService.Enabled).toBe(true)
	end)
end)
