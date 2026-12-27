--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const GoalNote = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_GoalNote"
)

local function lightTheStove(): string
	return "Light the stove"
end

local function nothing(): nil
	return nil
end

-- As much as a large phone has
local function room(): number
	return 300
end

describe("goalNote", function()
	it("should show that there is a note only while it can be read", function()
		const canRead, note = Vide.source(true), Vide.source(nil :: GoalNote.Reading?)
		const destroy, page = Vide.root(function()
			return GoalNote.goalNote(
				{ Words = lightTheStove, More = nothing, Reading = note },
				room
			)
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

	it("should make room for a second line, and take the whole page without one", function()
		const more = Vide.source("It is in the house" :: string?)
		const destroy, page = Vide.root(function()
			return GoalNote.goalNote(
				{ Words = lightTheStove, More = more, Reading = nothing },
				room
			)
		end)
		const words = page:FindFirstChild("Words", true) :: TextLabel
		const second = page:FindFirstChild("More", true) :: TextLabel
		expect(second.Text).toBe("It is in the house")
		expect(words.Position.Y.Offset + words.Size.Y.Offset).toBeLessThanOrEqual(
			second.Position.Y.Offset + 1
		)

		more(nil)
		expect(second.Text).toBe("")
		expect(words.Position.Y.Offset + words.Size.Y.Offset).toBeGreaterThan(
			second.Position.Y.Offset + 1
		)
		destroy()
	end)
end)

describe("middleIn", function()
	it("should be in the middle of a room that is wide enough", function()
		expect(GoalNote.middleIn(300, 1)).toBe(150)
	end)

	it("should keep a page that is too wide off the bars at the left", function()
		const narrow = 73
		const scale = GoalNote.scaleIn(narrow, true, 1)
		const width = scale * GoalNote.width(true, 1)
		expect(width).toBeGreaterThan(narrow)
		expect(GoalNote.middleIn(narrow, scale) - width / 2).toBe(0)
	end)
end)

describe("hasRoomForMore", function()
	it("should be on every page that is large enough to read it", function()
		expect(GoalNote.hasRoomForMore(1)).toBe(true)
		expect(GoalNote.hasRoomForMore(0.83)).toBe(true)
		expect(GoalNote.hasRoomForMore(0.5)).toBe(false)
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

describe("wordsAt", function()
	-- On the smallest phone, in a seat, while the money shows
	const SMALLEST = 0.5

	it("should be the whole goal where two rows fit", function()
		const goal = "Eat something. Light the stove"
		expect(GoalNote.wordsAt(goal, 1)).toBe(goal)
		expect(GoalNote.wordsAt(goal, 0.83)).toBe(goal)
	end)

	it("should be the first sentence where one row fits", function()
		expect(GoalNote.wordsAt("Eat something. Light the stove", SMALLEST)).toBe("Eat something.")
		expect(GoalNote.wordsAt("Lower the car. Wheels 4 of 4", SMALLEST)).toBe("Lower the car.")
	end)

	it("should leave a goal of one sentence alone", function()
		for _, goal in { "", "Wheels 2 of 4", "Eat something", "Step 1 of 3: Take a wheel" } do
			expect(GoalNote.wordsAt(goal, SMALLEST)).toBe(goal)
		end
	end)
end)
