--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const Page = require("@game/ServerScriptService/Modules/Shared/Look/Page")
const NoteCard = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_NoteCard"
)
const PartSetup = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/Implementation/_PartSetup"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const PartSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartSharedService"
)
const PlainEngine = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/PlainEngine"
)
const StartKit =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/StartKit")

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

	it("is the paper tag of a broken part, however often they fitted one", function()
		local why = "Worn out. Not needed yet."
		expect(NoteCard.lines("plugs", 0, true)).toEqual({ why })
		expect(NoteCard.lines("plugs", 3, true)).toEqual({ why })
	end)

	it("knows why each broken part that lies in the barn is broken", function()
		local other = PartSharedService:WhyBroken("no such part")
		local count = 0
		for _, thing in StartKit.getThings("a", "a.kettu", CFrame.identity) do
			local isOnCar = typeof(thing.At) == "string" and string.find(thing.At, "^car:") ~= nil
			local state = ItemSharedService:StateOf(thing.Condition :: number)
			if state == "broken" and not isOnCar then
				count += 1
				expect(NoteCard.lines(thing.Type, 0, true)).never.toEqual({ other })
			end
		end
		expect(count).toBeGreaterThan(5)
	end)

	it("knows every part that has a place on the engine", function()
		for slotId in PlainEngine.Slots :: { [string]: Vector3 } do
			local slot = Parts.Slots[slotId] :: Parts.Slot
			expect(NoteCard.lines(slot.Factory :: string, 0)).never.toBeNil()
		end
	end)
end)

describe("NoteCard.givesWay", function()
	it("leaves the place on the car free on a phone", function()
		expect(NoteCard.givesWay(true, true, false)).toBe(true)
	end)

	it("stays on the way there, and on a large screen", function()
		expect(NoteCard.givesWay(false, true, false)).toBe(false)
		expect(NoteCard.givesWay(true, false, false)).toBe(false)
	end)

	it("stays when it is the tag of a broken part", function()
		expect(NoteCard.givesWay(true, true, true)).toBe(false)
	end)
end)

describe("NoteCard.placeIn", function()
	it("ends left of the middle on phones", function()
		for _, view in { Vector2.new(568, 320), Vector2.new(685, 338), Vector2.new(800, 360) } do
			local corner, scale = NoteCard.placeIn(view, true)
			expect(corner.X + scale * Page.Size.X).toBeLessThan(view.X / 2)
		end
	end)

	it("leaves the button for the notes and the strip for putting down free on phones", function()
		-- Measured in the game. The first is under Roblox's bar with its red ring, and the
		-- second is that high over the lower edge.
		local BAR, NOTES, STRIP = 58, 30, 76
		-- The first one is 568 x 320 with a notch.
		for _, view in { Vector2.new(473, 298), Vector2.new(685, 338), Vector2.new(800, 360) } do
			local corner, scale = NoteCard.placeIn(view, true)
			expect(corner.Y).toBeGreaterThan(NOTES)
			expect(corner.Y + scale * Page.Size.Y).toBeLessThan(view.Y - BAR - STRIP)
		end
	end)

	it("is as large as drawn where there is room", function()
		local _, scale = NoteCard.placeIn(Vector2.new(1920, 1080), false)
		expect(scale).toBeCloseTo(1.1)
	end)
end)
