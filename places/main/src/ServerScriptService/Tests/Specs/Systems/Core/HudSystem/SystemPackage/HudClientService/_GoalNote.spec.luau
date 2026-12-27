--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TextService = game:GetService("TextService")

const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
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

	it("should have a second line for as long as there is one", function()
		const more = Vide.source(nil :: string?)
		const destroy, page = Vide.root(function()
			return GoalNote.goalNote(
				{ Words = lightTheStove, More = more, Reading = nothing },
				room
			)
		end)
		local function textOf(name: string): string?
			const label = page:FindFirstChild(name, true)
			return if label then (label :: TextLabel).Text else nil
		end
		expect(textOf("Words")).toBe("Light the stove")
		expect(textOf("More")).toBeNil()

		more("Drive to the house")
		more("It is in the house")
		expect(textOf("Words")).toBe("Light the stove")
		expect(textOf("More")).toBe("It is in the house")

		more(nil)
		expect(textOf("Words")).toBe("Light the stove")
		expect(textOf("More")).toBeNil()
		destroy()
	end)

	it("should have no second line on a page where nobody can read it", function()
		const destroy, page = Vide.root(function()
			return GoalNote.goalNote({
				Words = lightTheStove,
				More = function()
					return "It is in the house"
				end,
				Reading = nothing,
			}, function()
				return 73
			end)
		end)
		expect(page:FindFirstChild("More", true)).toBeNil()
		destroy()
	end)
end)

describe("a narrow page", function()
	it("should show every goal in full, also the longest ones", function()
		const goals = {
			"Food and battery 0 of 2",
			"Battery and seat 0 of 2",
			"1 of 3: Take a wheel in the barn",
			"2 of 3: Put it on the Kettu",
			"3 of 3: Work on its four bolts",
		}
		for _, width in { 73, 112, 150, 164, 300 } do
			for _, goal in goals do
				const destroy, page = Vide.root(function()
					return GoalNote.goalNote({
						Words = function()
							return goal
						end,
						More = nothing,
						Reading = nothing,
					}, function()
						return width
					end)
				end)
				const place = page:FindFirstChild("Place") :: Frame
				const scale = (place:FindFirstChildOfClass("UIScale") :: UIScale).Scale
				const words = page:FindFirstChild("Words", true) :: TextLabel
				const sizes =
					words:FindFirstChildOfClass("UITextSizeConstraint") :: UITextSizeConstraint
				const space = Vector2.new(
					(place.Size.X.Offset + words.Size.X.Offset) * scale,
					words.Size.Y.Scale * place.Size.Y.Offset * scale
				)
				const needs = TextService:GetTextSize(
					words.Text,
					sizes.MinTextSize,
					Theme.Hand,
					Vector2.new(space.X, math.huge)
				)
				expect(needs.X).toBeGreaterThan(0)
				expect(needs.X).toBeLessThanOrEqual(space.X)
				expect(needs.Y).toBeLessThanOrEqual(space.Y)
				expect(sizes.MaxTextSize).toBeGreaterThanOrEqual(sizes.MinTextSize)
				destroy()
			end
		end
	end)

	it("should keep a count in one row", function()
		expect(GoalNote.inRows("Food and battery 0 of 2")).toBe("Food and battery 0\u{A0}of\u{A0}2")
		expect(GoalNote.inRows("Get out of the van")).toBe("Get out of the van")
	end)

	it("should stay as high as a whole one that can be read, and no higher", function()
		-- What a phone's bar has room for, above the buttons of a driver
		const bar = 58
		for _, scale in { 0.5, 0.56, 0.7, 0.82 } do
			expect(scale * GoalNote.heightIn(scale)).toBeCloseTo(46)
			expect(scale * GoalNote.heightIn(scale)).toBeLessThan(bar)
		end
		expect(GoalNote.heightIn(1)).toBe(56)
		expect(GoalNote.heightIn(1.25)).toBe(56)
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
		-- A narrow page is higher, and its scrap hangs lower.
		expect(GoalNote.tapSize(0.5, 44).Y).toBeGreaterThan(0.5 * GoalNote.heightIn(0.5))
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
