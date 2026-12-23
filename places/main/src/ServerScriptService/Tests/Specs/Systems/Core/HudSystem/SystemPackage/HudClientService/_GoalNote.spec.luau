--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const GoalNote = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_GoalNote"
)

describe("goalNote", function()
	it("should show that there is a note only while it can be read", function()
		const canRead, note = Vide.source(true), Vide.source(nil :: GoalNote.Reading?)
		const destroy, page = Vide.root(function()
			return GoalNote.goalNote(function()
				return "Light the stove"
			end, note)
		end)
		const button = page:FindFirstChild("Tap") :: TextButton
		expect(button.Interactable).toBe(false)
		expect(page:FindFirstChild("Open", true)).toBeNil()

		note({
			CanRead = canRead,
			IsNew = function()
				return true
			end,
			Keys = {},
			Press = function() end,
		})
		const scrap = page:FindFirstChild("Open", true) :: Frame
		expect(button.Interactable).toBe(true)
		expect(scrap.Visible).toBe(true)

		canRead(false)
		expect(button.Interactable).toBe(false)
		expect(scrap.Visible).toBe(false)
		destroy()
	end)
end)

describe("tapSize", function()
	it("should never be smaller than a finger", function()
		const size = GoalNote.tapSize(0.5, 44)
		expect(size.Y).toBeGreaterThanOrEqual(44)
		expect(size.X).toBeGreaterThanOrEqual(44)
	end)

	it("should cover the page and the scrap that hangs from it", function()
		const small, large = GoalNote.tapSize(1, 44), GoalNote.tapSize(2, 44)
		expect(small.Y).toBeGreaterThan(44)
		expect(large).toEqual(2 * small)
	end)
end)

describe("scaleIn", function()
	it("should be as drawn on a phone with room for it", function()
		expect(GoalNote.scaleIn(300, true, 1)).toBe(1)
	end)

	it("should shrink where the bar has less room", function()
		expect(GoalNote.scaleIn(150, true, 1)).toBeCloseTo(0.75)
	end)

	it("should be larger on a PC, and grow with its screen", function()
		expect(GoalNote.scaleIn(1200, false, 1)).toBeGreaterThan(1)
		expect(GoalNote.scaleIn(2400, false, 2)).toBe(2 * GoalNote.scaleIn(1200, false, 1))
	end)
end)
