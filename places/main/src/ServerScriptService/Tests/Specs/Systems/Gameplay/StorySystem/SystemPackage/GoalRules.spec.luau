--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GoalRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/GoalRules"
)
const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)
const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)

type Goal = GoalRules.Goal
type Situation = GoalRules.Situation

-- What a page has room for in the second line
const MOST_LETTERS = 24

const built: NoteRules.Built = {}
for _, note in NoteCatalog.Notes do
	for _, fact in note.Facts do
		built[fact] = true
	end
end

-- A story at this note, with these facts
local function at(id: string, facts: { string }?): NoteRules.Story
	const story: NoteRules.Story = { note = id, facts = {} }
	for _, fact in facts or {} :: { string } do
		story.facts[fact] = true
	end
	return story
end

-- A new player who stands on their farm with empty hands, an empty bag and the money of
-- the first day, but for these changes
local function newPlayer(changes: { [string]: any }?): GoalRules.Look
	const situation: { [string]: any } = {
		IsSitting = false,
		Place = "Home",
		Home = "Koivuranta",
		HasFood = false,
		HasFirstBread = false,
		IsPayDue = false,
		HasDoneLetters = false,
		Cash = 300,
	}
	const look: { [string]: any } = {
		IsStarving = false,
		IsWheelOnCar = false,
		IsReadyToLower = false,
		Situation = situation,
	}
	for key, value in changes or {} :: { [string]: any } do
		const part = if key == "Holds" or look[key] ~= nil then look else situation
		part[key] = value
	end
	return look :: any
end

-- The same moment for somebody who isn't new
local function oldPlayer(changes: { [string]: any }?): GoalRules.Look
	const look = newPlayer(changes)
	look.Situation = nil
	return look
end

local function goalOf(story: NoteRules.Story, look: GoalRules.Look): Goal?
	return GoalRules.goal(story, built, look)
end

local function moreOf(story: NoteRules.Story, changes: { [string]: any }?): string?
	const goal = goalOf(story, newPlayer(changes))
	return if goal then goal.More else nil
end

describe("the goal card of somebody who isn't new", function()
	it("should have one line for one goal", function()
		expect(goalOf(at("stove"), oldPlayer())).toEqual({ Words = "Light the stove" })
		expect(goalOf(at("wheels", { "wheel_fl" }), oldPlayer())).toEqual({
			Words = "Wheels 1 of 4",
		})
	end)

	it("should put food first, and then the wheel", function()
		const wheels = at("wheels")
		expect(goalOf(wheels, oldPlayer({ IsStarving = true }))).toEqual({
			Words = "Eat something",
			More = "Wheels 0 of 4",
		})
		expect(goalOf(wheels, oldPlayer())).toEqual({
			Words = "Step 1 of 3: Take a wheel from the barn wall",
		})
		expect(goalOf(wheels, oldPlayer({ Holds = "wheel_steel" }))).toEqual({
			Words = "Step 2 of 3: Put the wheel on the Kettu",
		})
		expect(goalOf(wheels, oldPlayer({ IsWheelOnCar = true }))).toEqual({
			Words = "Step 3 of 3: Work on the wheel, four bolts",
		})
	end)

	it("should say that the car can come down, and the next goal below it", function()
		expect(goalOf(at("shop"), oldPlayer({ IsReadyToLower = true }))).toEqual({
			Words = "Lower the car",
			More = "Food and battery 0 of 2",
		})
	end)

	it("should say nothing more once nothing is left to do", function()
		expect(goalOf(at("supper"), oldPlayer())).toBeNil()
		expect(goalOf(at("supper"), oldPlayer({ IsStarving = true }))).toEqual({
			Words = "Eat something",
		})
	end)

	it("should fit on the page", function()
		for _, note in NoteCatalog.Notes do
			const goal = goalOf(at(note.Id), oldPlayer({ IsStarving = true })) :: Goal
			expect(#(goal.More or "")).toBeLessThanOrEqual(MOST_LETTERS)
		end
	end)
end)

describe("the goal card of a new player", function()
	it("should say where the stove is, from the van and on foot", function()
		expect(goalOf(at("stove"), newPlayer({ IsSitting = true }))).toEqual({
			Words = "Light the stove",
			More = "Drive to the house",
		})
		expect(moreOf(at("stove"))).toBe("It is in the house")
	end)

	it("should ask for the first bread between the stove and the first wheel", function()
		const bread = { HasFood = true, HasFirstBread = true }
		expect(goalOf(at("stove"), newPlayer(bread))).toEqual({
			Words = "Light the stove",
			More = "It is in the house",
		})
		expect(goalOf(at("wheels"), newPlayer(bread))).toEqual({
			Words = "Eat some bread",
			More = "It is in your bag",
		})
		expect(goalOf(at("wheels"), newPlayer({ HasFood = true }))).toEqual({
			Words = "1 of 3: Take a wheel",
			More = "From the left barn wall",
		})
		-- In a seat they can't open the bag.
		const sitting = { HasFood = true, HasFirstBread = true, IsSitting = true }
		expect(goalOf(at("wheels"), newPlayer(sitting))).toEqual({
			Words = "1 of 3: Take a wheel",
			More = "From the left barn wall",
		})
		-- Somebody who works already isn't stopped.
		const working = { HasFood = true, HasFirstBread = true, Holds = "wheel_steel" }
		expect(goalOf(at("wheels"), newPlayer(working))).toEqual({
			Words = "2 of 3: Put it on",
			More = "On the orange car",
		})
	end)

	it("should go on with the bolts and the other wheels", function()
		expect(goalOf(at("wheels"), newPlayer({ IsWheelOnCar = true }))).toEqual({
			Words = "3 of 3: Four bolts",
			More = "Press Work on wheel",
		})
		expect(goalOf(at("wheels", { "wheel_fl" }), newPlayer())).toEqual({
			Words = "Wheels 1 of 4",
			More = "The same way again",
		})
	end)

	it("should say where food is once they starve, and nothing else", function()
		expect(goalOf(at("wheels"), newPlayer({ IsStarving = true, HasFood = true }))).toEqual({
			Words = "Eat something",
			More = "It is in your bag",
		})
		expect(moreOf(at("wheels"), { IsStarving = true })).toBe("Buy it in the village")
		expect(moreOf(at("wheels"), { IsStarving = true, Place = "Village" })).toBe(
			"At Mirja's shop"
		)
	end)

	it("should lower the car alone, for as long as they are beside it", function()
		expect(goalOf(at("shop"), newPlayer({ IsReadyToLower = true }))).toEqual({
			Words = "Lower the car",
			More = "Hold the button in front",
		})
		expect(goalOf(at("shop"), newPlayer({ IsReadyToLower = true, Place = "Away" }))).toEqual({
			Words = "Food and battery 0 of 2",
			More = "Buy them in the village",
		})
	end)

	it("should say where to buy, and of how many things it speaks", function()
		expect(moreOf(at("shop"))).toBe("Buy them in the village")
		expect(moreOf(at("shop", { NoteCatalog.Food }))).toBe("Buy it in the village")
		expect(moreOf(at("shop"), { Place = "Village" })).toBe("At Mirja's shop")
		expect(moreOf(at("parts"))).toBe("At Mirja's shop, 185 D")
		expect(moreOf(at("parts", { NoteCatalog.bought("oilpump") }))).toBe("At Mirja's shop, 45 D")
	end)

	it("should count the letters, after the battery is out of the hands", function()
		const letters = at("letters")
		expect(moreOf(letters)).toBe("Take them at the board")
		expect(moreOf(letters, { Place = "Village", Holds = "battery_std" })).toBe(
			"Load the battery first"
		)
		expect(moreOf(letters, { Holds = "battery_std" })).toBe("Fit the battery first")
		expect(moreOf(letters, { Place = "Away", Holds = "battery_std" })).toBe(
			"Take them at the board"
		)
		expect(moreOf(letters, { Letters = 6 })).toBe("6 letters left")
		expect(moreOf(letters, { Letters = 1 })).toBe("1 letter left")
		expect(moreOf(letters, { IsPayDue = true })).toBe("Your pay comes soon")
	end)

	it("should put the battery in their hands before the next errand", function()
		for _, note in { at("shop"), at("parts") } do
			-- Also before they earn the money for it.
			for _, cash in { 0, 300 } do
				const holds = { Holds = "battery_std", Cash = cash }
				expect(moreOf(note, holds)).toBe("Fit the battery first")
				holds.Place = "Village"
				expect(moreOf(note, holds)).toBe("Load the battery first")
			end
		end
		expect(moreOf(at("shop"), { Holds = "oilpump" })).toBe("Buy them in the village")
	end)

	it("should say how to earn what they lack", function()
		const parts = at("parts")
		expect(moreOf(parts, { Cash = 185 })).toBe("At Mirja's shop, 185 D")
		expect(moreOf(parts, { Cash = 178 })).toBe("Earn 7 D at the board")
		expect(moreOf(parts, { Cash = 178, Place = "Village" })).toBe("Earn 7 D at the board")
		expect(moreOf(parts, { Cash = 178, Letters = 6 })).toBe("Post 6 letters")
		expect(moreOf(parts, { Cash = 178, Letters = 1 })).toBe("Post 1 letter")
		expect(moreOf(parts, { Cash = 178, IsPayDue = true })).toBe("Your pay comes soon")
		expect(moreOf(at("shop"), { Cash = 0 })).toBe("Earn 126 D at the board")
		-- With enough money the work can wait.
		expect(moreOf(parts, { Cash = 185, NextWork = "07:00" })).toBe("At Mirja's shop, 185 D")
	end)

	it("should say what to do until the morning when there is no work", function()
		const parts = at("parts")
		-- The gasket costs 45 D and the pump 140 D.
		expect(moreOf(parts, { Cash = 178, NextWork = "07:00" })).toBe("Buy one of them today")
		expect(moreOf(parts, { Cash = 45, NextWork = "07:00" })).toBe("Buy one of them today")
		expect(moreOf(parts, { Cash = 44, NextWork = "07:00" })).toBe("New jobs come at 07:00")
		const pump = at("parts", { NoteCatalog.bought("headgasket") })
		expect(moreOf(pump, { Cash = 133, NextWork = "07:00" })).toBe("New jobs come at 07:00")
	end)

	it("should say how to earn the food when they starve without the money", function()
		const story = at("wheels")
		const starves = { IsStarving = true, Cash = 5 }
		expect(goalOf(story, newPlayer(starves))).toEqual({
			Words = "Eat something",
			More = "Earn 1 D at the board",
		})
		expect(moreOf(story, { IsStarving = true, Cash = 6 })).toBe("Buy it in the village")
		expect(moreOf(story, { IsStarving = true, Cash = 0, HasFood = true })).toBe(
			"It is in your bag"
		)
	end)

	it("should not send somebody to the board who did the letters on another farm", function()
		const letters = at("letters")
		expect(goalOf(letters, newPlayer({ HasDoneLetters = true }))).toEqual({
			Words = "Deliver the letters",
		})
		expect(moreOf(letters, { HasDoneLetters = true, Letters = 6 })).toBe("6 letters left")
	end)

	it("should say what their farm is called, for the way home", function()
		expect(moreOf(at("battery"), { Place = "Village" })).toBe("Home is Koivuranta")
		expect(moreOf(at("battery"), { Place = "Away" })).toBe("Home is Koivuranta")
		expect(moreOf(at("battery"))).toBe("In the barn")
	end)

	it("should have one line where the plan has no second one", function()
		expect(goalOf(at("engine"), newPlayer())).toEqual({ Words = "Engine 0 of 6" })
		expect(goalOf(at("supper"), newPlayer())).toBeNil()
	end)

	it("should fit on the page", function()
		for _, note in NoteCatalog.Notes do
			for _, place in { "Home", "Village", "Away" } do
				for _, changes in
					{
						{},
						{ IsSitting = true },
						{ IsStarving = true },
						{ HasFood = true, HasFirstBread = true },
						{ IsReadyToLower = true },
						{ Holds = "wheel_steel" },
						{ IsWheelOnCar = true },
						{ Letters = 6 },
						{ Holds = "battery_std" },
						{ Cash = 0 },
						{ Cash = 0, Letters = 6 },
						{ Cash = 0, IsPayDue = true },
						{ Cash = 0, NextWork = "07:00" },
						{ Cash = 139, NextWork = "07:00" },
						{ Cash = 0, IsStarving = true },
					} :: { { [string]: any } }
				do
					changes.Place = place
					const more = moreOf(at(note.Id), changes)
					expect(#(more or "")).toBeLessThanOrEqual(MOST_LETTERS)
				end
			end
		end
	end)
end)

describe("GoalRules.canPay", function()
	it("should count what the note asks to buy and nobody bought yet", function()
		-- The battery costs 120 D, and the cheapest food 6 D.
		expect(GoalRules.canPay(at("shop"), 126, false)).toBe("All")
		expect(GoalRules.canPay(at("shop"), 125, false)).toBe("One")
		expect(GoalRules.canPay(at("shop"), 5, false)).toBe("Nothing")
		const food = at("shop", { NoteCatalog.Food })
		expect(GoalRules.canPay(food, 120, false)).toBe("All")
		expect(GoalRules.canPay(food, 119, false)).toBe("Nothing")
		const pump = at("parts", { NoteCatalog.bought("oilpump") })
		expect(GoalRules.canPay(pump, 45, false)).toBe("All")
		expect(GoalRules.canPay(pump, 44, false)).toBe("Nothing")
	end)

	it("should ask for no money where nothing has to be bought", function()
		for _, id in { "stove", "wheels", "letters", "engine", "battery", "supper" } do
			expect({ id, GoalRules.canPay(at(id), 0, false) }).toEqual({ id, "All" })
		end
	end)

	it("should ask only for the cheapest food when that is what they need", function()
		expect(GoalRules.canPay(at("parts"), 5, true)).toBe("Nothing")
		expect(GoalRules.canPay(at("parts"), 6, true)).toBe("All")
		-- Also when somebody already bought some for the note
		expect(GoalRules.canPay(at("shop", { NoteCatalog.Food }), 5, true)).toBe("Nothing")
	end)
end)
