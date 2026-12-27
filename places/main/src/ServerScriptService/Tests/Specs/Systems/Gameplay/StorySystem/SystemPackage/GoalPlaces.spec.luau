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
		expect(pick("letters", "Shop", { Holds = "OtherPart" })).toBe("Van")
		expect(pick("battery", "Village", { Holds = "OtherPart" })).toBe("Van")
		expect(pick("letters", "Village", { Holds = "OtherPart", IsVanHere = false })).toBe("Jobs")
	end)

	it("leads to the job board, and leaves the rest to the letters' own marks", function()
		expect(pick("letters", "Village")).toBe("Jobs")
		expect(pick("letters", "Shop")).toBe("Jobs")
		expect(pick("letters", "Village", { Letters = "WithThem" })).toBe("None")
		expect(pick("letters", "Yard", { Letters = "WithThem" })).toBe("None")
	end)

	it("doesn't lead to an empty job board", function()
		expect(pick("letters", "Village", { Letters = "Gone" })).toBe("None")
		expect(pick("letters", "Yard", { Letters = "Gone" })).toBe("None")
		-- The battery still goes into the van, and the shop is always there.
		expect(pick("letters", "Village", { Letters = "Gone", Holds = "OtherPart" })).toBe("Van")
		expect(pick("parts", "Village", { Letters = "Gone" })).toBe("Shop")
	end)

	it("leads somebody who starves to food first", function()
		expect(pick("wheels", "Barn", { Starves = "WithoutFood" })).toBe("Van")
		expect(pick("stove", "Yard", { Starves = "WithoutFood", IsInSeat = true })).toBe("Gate")
		expect(pick("letters", "Village", { Starves = "WithoutFood" })).toBe("Shop")
		expect(pick("letters", "Shop", { Starves = "WithoutFood" })).toBe("None")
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

describe("GoalPlaces.isAtCar", function()
	-- Over the roof of a car that stands at 100, 200
	local MARK = Vector3.new(100, 8, 200)

	it("is true while the big button is on the car, whatever its height", function()
		-- A front hub and the nose of the Kettu, and the back of the van's cargo bay
		expect(GoalPlaces.isAtCar("Kettu", MARK, Vector3.new(102.4, 1, 195.7))).toBe(true)
		expect(GoalPlaces.isAtCar("Kettu", MARK, Vector3.new(100, 2, 192.8))).toBe(true)
		expect(GoalPlaces.isAtCar("Van", MARK, Vector3.new(101.1, 2, 206.4))).toBe(true)
	end)

	it("is false without a button, and for one on something else", function()
		expect(GoalPlaces.isAtCar("Kettu", MARK, nil)).toBe(false)
		expect(GoalPlaces.isAtCar("Van", MARK, Vector3.new(100, 2, 212))).toBe(false)
	end)

	it("is about the cars only", function()
		expect(GoalPlaces.isAtCar("Stove", MARK, MARK)).toBe(false)
	end)
end)
