--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NoteCard = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_NoteCard"
)
const PartSetup = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/Implementation/_PartSetup"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const PlainEngine = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/PlainEngine"
)

PartSetup:Init()

describe("NoteCard.lines", function()
	it("says where a part goes, what goes first, and its bolts", function()
		expect(NoteCard.lines("oilpan", 0)).toEqual({
			"Under the engine on the stand. It closes the bottom.",
			"First: the oil pump.",
			"Then turn its 7 bolts.",
		})
	end)

	it("tells of a part without bolts", function()
		expect(table.concat(NoteCard.lines("headgasket", 0) or {}, " ")).toMatch("no bolts")
	end)

	it("is gone after the first fit, and never there for other things", function()
		expect(NoteCard.lines("oilpan", 1)).toBeNil()
		expect(NoteCard.lines("firewood", 0)).toBeNil()
	end)

	it("knows every part that has a place on the engine", function()
		for slotId in PlainEngine.Slots :: { [string]: Vector3 } do
			local slot = Parts.Slots[slotId] :: Parts.Slot
			expect(NoteCard.lines(slot.Factory :: string, 0)).never.toBeNil()
		end
	end)
end)
