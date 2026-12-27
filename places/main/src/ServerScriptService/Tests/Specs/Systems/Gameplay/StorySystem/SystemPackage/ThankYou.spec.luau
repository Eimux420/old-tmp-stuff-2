--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)
const ThankYou =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/ThankYou")

local function wordsFor(isSaved: boolean, isEngineNext: boolean): string
	const lines = ThankYou.linesOf(ThankYou.idFor(isSaved, isEngineNext))
	return table.concat(assert(lines, "every card has lines"), "\n")
end

describe("ThankYou", function()
	it("thanks, says that the farm is saved and names the engine", function()
		expect(wordsFor(true, true)).toBe(
			"Thank you for playing!\n"
				.. "Your farm is saved, so you can stop here.\n"
				.. "Or play on: the engine is next."
		)
	end)

	it("says nothing of the save while the game knows that saving fails", function()
		for _, isEngineNext in { true, false } do
			const words = wordsFor(false, isEngineNext)
			expect(words).toContain("Thank you for playing!")
			expect(words).never.toContain("saved")
		end
		expect(wordsFor(false, true)).toContain("the engine is next")
	end)

	it("says nothing of the engine once it is built", function()
		for _, isSaved in { true, false } do
			const words = wordsFor(isSaved, false)
			expect(words).toContain("Thank you for playing!")
			expect(words).never.toContain("engine")
		end
		expect(wordsFor(true, false)).toContain("Your farm is saved")
	end)

	it("has no lines for a note of Halvor's", function()
		for _, note in NoteCatalog.Notes do
			expect(ThankYou.linesOf(note.Id)).toBeNil()
		end
	end)
end)
