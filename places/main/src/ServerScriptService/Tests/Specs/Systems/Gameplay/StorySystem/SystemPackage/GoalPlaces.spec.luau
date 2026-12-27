--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GoalPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/GoalPlaces"
)
const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)

-- Somebody on foot with empty hands, whose van stands beside them. changes is what is
-- different.
local function pick(note: string, spot: GoalPlaces.Spot, changes: { [string]: any }?): string
	local look: { [string]: any } = {
		Note = note,
		Spot = spot,
		IsInSeat = false,
		Holds = "Nothing",
		Wheel = "None",
		IsReadyToLower = false,
		IsVanHere = true,
		Letters = "OnBoard",
		Logs = "Gone",
		IsShort = false,
		Starves = "No",
		HasToEat = false,
	}
	if changes then
		for name, value in changes do
			look[name] = value
		end
	end
	return GoalPlaces.pick(look :: any) or "None"
end

describe("GoalPlaces.pick", function()
	it("leads to the house, and in it to the stove", function()
		expect(pick("stove", "Yard", { IsInSeat = true })).toBe("House")
		expect(pick("stove", "Barn")).toBe("House")
		expect(pick("stove", "House")).toBe("Stove")
	end)

	it("leads to the first wheel and with it to the Kettu", function()
		expect(pick("wheels", "House")).toBe("Barn")
		expect(pick("wheels", "Barn")).toBe("Wheels")
		expect(pick("wheels", "Barn", { Holds = "Wheel" })).toBe("Kettu")
		expect(pick("wheels", "Yard", { Holds = "Wheel" })).toBe("Barn")
	end)

	it("waits with the first wheel until they ate, or took one anyway", function()
		expect(pick("wheels", "House", { HasToEat = true })).toBe("None")
		expect(pick("wheels", "Barn", { HasToEat = true, Holds = "Wheel" })).toBe("Kettu")
		-- In a seat there is no bag, and the card asks for the wheel.
		expect(pick("wheels", "Yard", { HasToEat = true, IsInSeat = true })).toBe("Barn")
		-- Nowhere else
		expect(pick("stove", "Yard", { HasToEat = true })).toBe("House")
		expect(pick("letters", "Village", { HasToEat = true })).toBe("Jobs")
	end)

	it("leaves them alone with the bolts and the other wheels", function()
		expect(pick("wheels", "Barn", { Wheel = "Loose" })).toBe("None")
		expect(pick("wheels", "Barn", { Wheel = "Tight" })).toBe("None")
		expect(pick("wheels", "Barn", { Wheel = "Tight", Holds = "Wheel" })).toBe("None")
	end)

	it("leads back to the Kettu to lower it", function()
		expect(pick("shop", "Barn", { IsReadyToLower = true })).toBe("Kettu")
		expect(pick("shop", "Yard", { IsReadyToLower = true })).toBe("Barn")
		-- Not from the village
		expect(pick("shop", "Village", { IsReadyToLower = true })).toBe("Shop")
	end)

	it("leads to the van, out of the gate and to the shop", function()
		expect(pick("shop", "Barn")).toBe("Van")
		expect(pick("shop", "Yard", { IsInSeat = true })).toBe("Gate")
		expect(pick("shop", "Yard", { IsVanHere = false })).toBe("Gate")
		expect(pick("shop", "Away", { IsInSeat = true })).toBe("None")
		expect(pick("shop", "Village", { IsInSeat = true })).toBe("Shop")
		expect(pick("shop", "Shop")).toBe("None")
	end)

	it("lets them load what they bought first", function()
		expect(pick("letters", "Shop", { Holds = "KettuPart" })).toBe("Van")
		expect(pick("battery", "Village", { Holds = "EnginePart" })).toBe("Van")
		expect(pick("parts", "Village", { Holds = "OtherThing" })).toBe("Van")
		expect(pick("letters", "Village", { Holds = "KettuPart", IsVanHere = false })).toBe("Jobs")
	end)

	it("leads into the barn with a part at home, whatever the note says", function()
		for _, note in { "shop", "letters", "parts", "engine", "battery" } do
			expect({ note, pick(note, "Yard", { Holds = "KettuPart" }) }).toEqual({ note, "Barn" })
			expect({ note, pick(note, "Barn", { Holds = "KettuPart" }) }).toEqual({ note, "Kettu" })
			-- The engine stands beside the car, and the part's own marks show the place.
			expect({ note, pick(note, "Yard", { Holds = "EnginePart" }) }).toEqual({ note, "Barn" })
			expect({ note, pick(note, "Barn", { Holds = "EnginePart" }) }).toEqual({ note, "None" })
		end
		expect(pick("letters", "Yard", { Holds = "KettuPart", Letters = "WithThem" })).toBe("Barn")
		-- Anything else, such as a log or a broken part, goes nowhere there.
		expect(pick("shop", "Yard", { Holds = "OtherThing" })).toBe("Van")
	end)

	it("leads to the job board, and leaves the rest to the letters' own marks", function()
		expect(pick("letters", "Village")).toBe("Jobs")
		expect(pick("letters", "Shop")).toBe("Jobs")
		expect(pick("letters", "Village", { Letters = "WithThem" })).toBe("None")
		expect(pick("letters", "Yard", { Letters = "WithThem" })).toBe("None")
	end)

	it("leads somebody to work who lacks the money, and to no shop", function()
		for _, note in { "shop", "parts" } do
			expect(pick(note, "Village", { IsShort = true })).toBe("Jobs")
			expect(pick(note, "Shop", { IsShort = true })).toBe("Jobs")
			expect(pick(note, "Yard", { IsShort = true })).toBe("Van")
		end
		local logs = { IsShort = true, Letters = "Gone", Logs = "OnBoard" }
		expect(pick("parts", "Village", logs)).toBe("Jobs")
		-- With the letters or the logs those have the marks, and at home the van.
		local letters = { IsShort = true, Letters = "WithThem", Logs = "OnBoard" }
		expect(pick("parts", "Village", letters)).toBe("None")
		expect(pick("parts", "Yard", letters)).toBe("Van")
		local hasLogs = { IsShort = true, Letters = "Gone", Logs = "WithThem" }
		expect(pick("parts", "Village", hasLogs)).toBe("None")
		expect(pick("parts", "Yard", hasLogs)).toBe("Van")
	end)

	it("leads nowhere while they lack the money and there is no work", function()
		local waits = { IsShort = true, Letters = "Gone", Logs = "Gone" }
		expect(pick("parts", "Village", waits)).toBe("None")
		expect(pick("parts", "Yard", waits)).toBe("None")
	end)

	it("leaves the village to the marks of the logs, and leads on at home", function()
		expect(pick("parts", "Village", { Logs = "WithThem" })).toBe("None")
		expect(pick("parts", "Village", { Logs = "WithThem", Holds = "OtherThing" })).toBe("None")
		expect(pick("parts", "Yard", { Logs = "WithThem" })).toBe("Van")
		expect(pick("battery", "Yard", { Logs = "WithThem" })).toBe("Barn")
		-- But food comes first for who can pay it.
		local starves = { Logs = "WithThem", Holds = "OtherThing", Starves = "WithoutFood" }
		expect(pick("parts", "Village", starves)).toBe("Shop")
		expect(pick("parts", "Shop", starves)).toBe("None")
		starves.IsShort = true
		expect(pick("parts", "Village", starves)).toBe("None")
	end)

	it("doesn't lead to an empty job board", function()
		expect(pick("letters", "Village", { Letters = "Gone" })).toBe("None")
		expect(pick("letters", "Yard", { Letters = "Gone" })).toBe("None")
		-- The battery still goes into the van, and the shop is always there.
		expect(pick("letters", "Village", { Letters = "Gone", Holds = "KettuPart" })).toBe("Van")
		expect(pick("parts", "Village", { Letters = "Gone" })).toBe("Shop")
	end)

	it("leads somebody who starves to food first", function()
		expect(pick("wheels", "Barn", { Starves = "WithoutFood" })).toBe("Van")
		expect(pick("stove", "Yard", { Starves = "WithoutFood", IsInSeat = true })).toBe("Gate")
		expect(pick("letters", "Village", { Starves = "WithoutFood" })).toBe("Shop")
		expect(pick("letters", "Shop", { Starves = "WithoutFood" })).toBe("None")
		-- Without money for it the work comes first, and without work the usual goal.
		local poor = { Starves = "WithoutFood", IsShort = true }
		expect(pick("wheels", "Barn", poor)).toBe("Van")
		expect(pick("wheels", "Village", poor)).toBe("Jobs")
		poor.Letters = "Gone"
		expect(pick("wheels", "Barn", poor)).toBe("Wheels")
		-- Theirs is in the bag, and no way leads there.
		expect(pick("wheels", "Barn", { Starves = "WithFood" })).toBe("None")
		expect(pick("letters", "Village", { Starves = "WithFood" })).toBe("None")
	end)

	it("leads into the barn with the battery", function()
		expect(pick("battery", "Yard", { IsInSeat = true })).toBe("Barn")
		expect(pick("battery", "Barn")).toBe("None")
		expect(pick("battery", "Away")).toBe("None")
	end)

	it("knows every place that it names, and every note that it asks for", function()
		local notes: { [string]: boolean? } = {}
		for _, note in NoteCatalog.Notes do
			notes[note.Id] = true
			for _, spot: GoalPlaces.Spot in
				{ "House", "Barn", "Yard", "Shop", "Village", "Away" } :: { GoalPlaces.Spot }
			do
				local name = pick(note.Id, spot)
				if name ~= "None" then
					expect(GoalPlaces.Words[name :: GoalPlaces.Name]).never.toBeNil()
				end
			end
		end
		for _, id in { "stove", "wheels", "shop", "letters", "parts", "battery" } do
			expect({ id, notes[id] } :: { any }).toEqual({ id, true } :: { any })
		end
	end)
end)
