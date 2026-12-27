--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)
const StoryDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StoryDrawer"
)

const mend = StoryDrawer.Mend :: (any) -> (NoteRules.Story, { string })

describe("StoryDrawer", function()
	it("starts a new farm at the first note", function()
		local story = StoryDrawer.Blank()

		expect(story).toEqual({ note = "stove", facts = {} })
		expect(StoryDrawer.Problem(story)).toBeNil()
	end)

	it("finds a note and a fact that the game doesn't have", function()
		expect(StoryDrawer.Problem({ note = "moon", facts = {} })).toBe("there is no note moon")
		expect(StoryDrawer.Problem({ note = "stove", facts = { moon = true } })).toBe(
			"its fact moon is true"
		)
	end)

	it("mends a save, keeps what it knows and says what it left out", function()
		local story, notes = mend({ note = "moon", facts = { stove = true, moon = true } })

		expect(story).toEqual({ note = "stove", facts = { stove = true } })
		expect(#notes).toBe(2)
		expect(StoryDrawer.Problem(story)).toBeNil()
	end)

	it("keeps that the owner was thanked, so the card doesn't come again", function()
		expect(StoryDrawer.Problem({ note = "engine", facts = {}, thanked = true })).toBeNil()

		local story, notes = mend({ note = "engine", facts = {}, thanked = true })

		expect(story).toEqual({ note = "engine", facts = {}, thanked = true })
		expect(notes).toEqual({})
	end)

	it("opens a save from before the thank-you card as it is", function()
		local story, notes = mend({ note = "engine", facts = { stove = true } })

		expect(story).toEqual({ note = "engine", facts = { stove = true } })
		expect(notes).toEqual({})
		expect(StoryDrawer.Problem(story)).toBeNil()
	end)

	it("finds and leaves out thanks that are no yes", function()
		expect(StoryDrawer.Problem({ note = "engine", facts = {}, thanked = false })).toBe(
			"its thanked is false"
		)

		local story, notes = mend({ note = "engine", facts = {}, thanked = false })

		expect(story.thanked).toBeNil()
		expect(#notes).toBe(1)
	end)

	it("mends a save without facts", function()
		local story = mend({ note = "wheels" })

		expect(story).toEqual({ note = "wheels", facts = {} })
	end)
end)
