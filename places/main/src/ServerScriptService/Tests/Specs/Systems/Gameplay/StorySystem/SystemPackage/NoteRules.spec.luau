--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)
const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)

local function everything(): NoteRules.Built
	local built: NoteRules.Built = {}
	for _, note in NoteCatalog.Notes do
		for _, fact in note.Facts do
			built[fact] = true
		end
	end
	return built
end

local function at(id: string): NoteRules.Story
	return { note = id, facts = {} }
end

describe("NoteCatalog", function()
	it("asks only for slots and parts that the game has", function()
		local others = {
			[NoteCatalog.Stove] = true,
			[NoteCatalog.Food] = true,
			[NoteCatalog.Letters] = true,
			[NoteCatalog.Motor] = true,
		}
		for id in Parts.Types do
			others[NoteCatalog.bought(id)] = true
		end
		for _, partType in Parts.Types :: { [string]: Parts.PartType } do
			for _, slot in partType.Slots do
				others[slot] = true
			end
		end
		for fact in everything() do
			expect({ fact, others[fact] } :: { any }).toEqual({ fact, true } :: { any })
		end
	end)

	it("ends with a note that asks for nothing, and only there", function()
		for index, note in NoteCatalog.Notes do
			expect(#note.Facts == 0).toBe(index == #NoteCatalog.Notes)
			expect(note.Goal == nil).toBe(index == #NoteCatalog.Notes)
		end
	end)
end)

describe("NoteRules", function()
	it("starts with the stove, and goes on to the wheels once it burns", function()
		local built = everything()
		local story = NoteRules.new()
		expect(NoteRules.line(story, built)).toBe("Light the stove")

		expect(NoteRules.tell(story, "stove", true, built)).toBe(true)

		expect(NoteRules.line(story, built)).toBe("Wheels 0 of 4")
	end)

	it("counts along, and back when a wheel comes off again", function()
		local built = everything()
		local story = at("wheels")

		NoteRules.tell(story, "wheel_fl", true, built)
		NoteRules.tell(story, "wheel_rr", true, built)
		expect(NoteRules.line(story, built)).toBe("Wheels 2 of 4")
		NoteRules.tell(story, "wheel_fl", false, built)

		expect(NoteRules.line(story, built)).toBe("Wheels 1 of 4")
	end)

	it("says that nothing changed when it hears the same again", function()
		local built = everything()
		local story = at("wheels")

		expect(NoteRules.tell(story, "wheel_fl", true, built)).toBe(true)
		expect(NoteRules.tell(story, "wheel_fl", true, built)).toBe(false)
		expect(NoteRules.tell(story, "wheel_fr", false, built)).toBe(false)
	end)

	it("keeps a note done when its wheel comes off later", function()
		local built = everything()
		local story = at("shop")
		story.facts.wheel_fl = true

		NoteRules.tell(story, "wheel_fl", false, built)

		expect(story.note).toBe("shop")
	end)

	it("passes a note whose work was done before it came", function()
		local built = everything()
		local story = at("letters")
		NoteRules.tell(story, NoteCatalog.bought("oilpump"), true, built)
		NoteRules.tell(story, NoteCatalog.bought("headgasket"), true, built)
		expect(story.note).toBe("letters")

		NoteRules.tell(story, "letters", true, built)

		expect(story.note).toBe("battery")
	end)

	it("doesn't wait for something that the game can't report yet", function()
		local built = everything()
		built[NoteCatalog.Food] = nil
		built[NoteCatalog.Letters] = nil
		local story = at("shop")
		expect(NoteRules.line(story, built)).toBe("Food and battery")

		NoteRules.tell(story, NoteCatalog.bought("battery_std"), true, built)

		expect(story.note).toBe("parts")
	end)

	it("goes from the shop to the letters, the parts, and the battery's place", function()
		local built = everything()
		built[NoteCatalog.Motor] = nil
		local story = at("shop")

		NoteRules.tell(story, NoteCatalog.bought("battery_std"), true, built)
		expect(NoteRules.line(story, built)).toBe("Food and battery 1 of 2")
		NoteRules.tell(story, NoteCatalog.Food, true, built)
		expect(NoteRules.line(story, built)).toBe("Deliver the letters")
		NoteRules.tell(story, NoteCatalog.Letters, true, built)
		expect(NoteRules.line(story, built)).toBe("Pump and gasket 0 of 2")
		NoteRules.tell(story, NoteCatalog.bought("oilpump"), true, built)
		NoteRules.tell(story, NoteCatalog.bought("headgasket"), true, built)
		expect(NoteRules.line(story, built)).toBe("Battery and seat 0 of 2")
	end)

	it("settles an old farm on the first note with something to do", function()
		local built = everything()
		local story = at("stove")
		story.facts.stove = true

		expect(NoteRules.settle(story, built)).toBe(true)
		expect(story.note).toBe("wheels")
		expect(NoteRules.settle(story, built)).toBe(false)
	end)

	it("thanks a farm once, also one whose save is from before the card", function()
		local story = at("engine")

		expect(NoteRules.thank(story)).toBe(true)
		expect(story.thanked).toBe(true)
		expect(NoteRules.thank(story)).toBe(false)
	end)

	it("teaches the first wheel in three steps, and only that one", function()
		local built = everything()
		local story = at("wheels")
		expect(NoteRules.lesson(story, built, false, false)).toContain("Step 1 of 3")
		expect(NoteRules.lesson(story, built, true, false)).toContain("Step 2 of 3")
		expect(NoteRules.lesson(story, built, false, true)).toContain("Step 3 of 3")

		NoteRules.tell(story, "wheel_fl", true, built)

		expect(NoteRules.lesson(story, built, true, false)).toBeNil()
		expect(NoteRules.lesson(at("stove"), built, false, false)).toBeNil()
	end)

	it("skips one note at a time, until the last", function()
		local built = everything()
		local story = NoteRules.new()
		for index = 2, #NoteCatalog.Notes do
			expect(NoteRules.skip(story, built)).toBe(true)
			expect(story.note).toBe(NoteCatalog.Notes[index].Id)
		end

		expect(NoteRules.skip(story, built)).toBe(false)
		expect(NoteRules.line(story, built)).toBeNil()
	end)
end)
