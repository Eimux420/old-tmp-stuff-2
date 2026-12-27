--!strict

const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)
const MoneyRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/MoneyRules"
)
const NoteCatalog = require("./NoteCatalog")
const NoteRules = require("./NoteRules")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

type Story = NoteRules.Story

--[[
	What stands on a player's goal card: one goal in the first line. The second line
	tells a new player where or how. Everybody else has one only while something comes
	before the goal of the note, which stands there then.
]]
local Module = {}

export type Goal = {
	Words: string,
	-- The second line. It is as wide as the page with 24 letters.
	More: string?,
}

-- On the farm where the player is at home, in the village, or anywhere else
export type Place = "Home" | "Village" | "Away"

-- What somebody can pay of the things that their card asks them to buy
export type CanPay = "All" | "One" | "Nothing"

-- What only the second line of a new player asks for
export type Situation = {
	IsSitting: boolean,
	Place: Place,
	-- The name of their farm, as the road signs say it
	Home: string,
	-- Whether something against hunger is in their backpack
	HasFood: boolean,
	-- Whether bread is in there, and they never ate and never had a wheel in their hands
	HasFirstBread: boolean,
	-- How many letters they still have to post, or nil without any
	Letters: number?,
	-- Whether all are posted, and the pay is on its way
	IsPayDue: boolean,
	-- Whether they were ever paid for letters, here or on another farm
	HasDoneLetters: boolean,
	-- What is in their pocket, in daler
	Cash: number,
	-- What the clock shows when the board has letters again, or nil while they have work
	NextWork: string?,
}

export type Look = {
	IsStarving: boolean,
	-- The type of the part in their hands, or nil for a broken one, which is of no use
	Holds: string?,
	IsWheelOnCar: boolean,
	IsReadyToLower: boolean,
	-- Nil for somebody who isn't new
	Situation: Situation?,
}

type More = (situation: Situation, look: Look, story: Story, left: number) -> string?

-- The types of the parts that the card asks to carry
Module.Wheel = "wheel_steel"
const BATTERY = "battery_std"

const EAT, LOWER = "Eat something", "Lower the car"
const IN_BAG, AT_SHOP = "It is in your bag", "At Mirja's shop"
const PAY_COMES = "Your pay comes soon"
-- The steps of the lesson for the first wheel, for everybody and for a new player
const LESSON = {
	"Take a wheel from the barn wall",
	"Put the wheel on the Kettu",
	"Work on the wheel, four bolts",
}
const FIRST_LESSON: { Goal } = {
	{ Words = "Take a wheel", More = "From the left barn wall" },
	{ Words = "Put it on", More = "On the orange car" },
	-- The close view opens by itself. This is for who left it too early.
	{ Words = "Four bolts", More = "Press Work on wheel" },
}

-- What the notes ask them to buy, by the fact that somebody did, in daler
const PRICES: { [string]: number? } = {}
for _, id in { BATTERY, "oilpump", "headgasket" } do
	PRICES[NoteCatalog.bought(id)] = (Parts.Types[id] :: Parts.PartType).Price
end
-- The cheapest food is enough.
for _, food in FoodCatalog.List do
	if not food.IsDrink then
		PRICES[NoteCatalog.Food] = math.min(PRICES[NoteCatalog.Food] or math.huge, food.Price)
	end
end

local function whereToBuy(situation: Situation, count: number): string
	if situation.Place == "Village" then
		return AT_SHOP
	end
	return if count == 1 then "Buy it in the village" else "Buy them in the village"
end

-- What the things cost that the card asks for and nobody has bought yet: all of them, and
-- the cheapest. needsFood says that this is food, because they starve and have none.
local function pricesLeft(story: Story, needsFood: boolean): (number, number)
	local all, least = 0, math.huge
	local facts: { string } = if needsFood
		then { NoteCatalog.Food }
		else NoteRules.current(story).Facts
	for _, fact in facts do
		local price = PRICES[fact]
		if price and (needsFood or not story.facts[fact]) then
			all += price
			least = math.min(least, price)
		end
	end
	return all, least
end

--[[
	What somebody with this much money can pay of the things that their card asks them to
	buy. needsFood says that this is food, because they starve and have none.
]]
function Module.canPay(story: Story, cash: number, needsFood: boolean): CanPay
	local all, least = pricesLeft(story, needsFood)
	if cash >= all then
		return "All"
	end
	return if cash >= least then "One" else "Nothing"
end

-- Such as "1 letter" or "6 letters"
local function countOf(letters: number): string
	return if letters == 1 then "1 letter" else `{letters} letters`
end

-- How they come to the money that they lack for this, or nil while they have enough
local function howToEarn(situation: Situation, story: Story, needsFood: boolean): string?
	local canPay = Module.canPay(story, situation.Cash, needsFood)
	if canPay == "All" then
		return nil
	elseif situation.Letters then
		return `Post {countOf(situation.Letters)}`
	elseif situation.IsPayDue then
		return PAY_COMES
	elseif situation.NextWork == nil then
		local all = pricesLeft(story, needsFood)
		return `Earn {MoneyRules.words(all - situation.Cash)} at the board`
	elseif canPay == "One" then
		-- There is no work until the morning, so the other one waits for it.
		return "Buy one of them today"
	end
	return `New jobs come at {situation.NextWork}`
end

-- What to do first with the battery in their hands, or nil without it
local function batteryFirst(situation: Situation, look: Look): string?
	if look.Holds ~= BATTERY then
		return nil
	elseif situation.Place == "Home" then
		return "Fit the battery first"
	end
	return if situation.Place == "Village" then "Load the battery first" else nil
end

-- By the id of the note
const MORE: { [string]: More? } = {
	stove = function(situation: Situation): string
		return if situation.IsSitting then "Drive to the house" else "It is in the house"
	end,
	wheels = function(): string
		return "The same way again"
	end,
	shop = function(situation: Situation, look: Look, story: Story, left: number): string
		return batteryFirst(situation, look)
			or howToEarn(situation, story, false)
			or whereToBuy(situation, left)
	end,
	letters = function(situation: Situation, look: Look): string?
		local first = batteryFirst(situation, look)
		if first then
			return first
		elseif situation.Letters then
			return `{countOf(situation.Letters)} left`
		elseif situation.IsPayDue then
			return PAY_COMES
		end
		-- Who did it before knows the board, and may have to wait for new letters.
		return if situation.HasDoneLetters then nil else "Take them at the board"
	end,
	parts = function(situation: Situation, look: Look, story: Story): string
		local all = pricesLeft(story, false)
		return batteryFirst(situation, look)
			or howToEarn(situation, story, false)
			or `{AT_SHOP}, {MoneyRules.words(all)}`
	end,
	battery = function(situation: Situation): string
		return if situation.Place == "Home" then "In the barn" else `Home is {situation.Home}`
	end,
}

local function forOthers(story: Story, built: NoteRules.Built, look: Look): Goal?
	local line = NoteRules.line(story, built)
	if look.IsStarving then
		return { Words = EAT, More = line }
	end
	local step = NoteRules.lessonStep(story, built, look.Holds == Module.Wheel, look.IsWheelOnCar)
	if step then
		return { Words = `Step {step} of {#LESSON}: {LESSON[step]}` }
	end
	-- No note asks for it, and nothing else on the screen says it.
	if look.IsReadyToLower then
		return { Words = LOWER, More = line }
	end
	return if line then { Words = line } else nil
end

local function forNewPlayer(
	story: Story,
	built: NoteRules.Built,
	look: Look,
	situation: Situation
): Goal?
	if look.IsStarving then
		local where = if situation.HasFood
			then IN_BAG
			else howToEarn(situation, story, true) or whereToBuy(situation, 1)
		return { Words = EAT, More = where }
	end
	local step = NoteRules.lessonStep(story, built, look.Holds == Module.Wheel, look.IsWheelOnCar)
	-- In a seat there is no bag.
	if step == 1 and situation.HasFirstBread and not situation.IsSitting then
		return { Words = "Eat some bread", More = IN_BAG }
	elseif step then
		local lesson = FIRST_LESSON[step]
		return { Words = `{step} of {#FIRST_LESSON}: {lesson.Words}`, More = lesson.More }
	end
	-- From anywhere else the next goal is what they can do.
	if look.IsReadyToLower and situation.Place == "Home" then
		return { Words = LOWER, More = "Hold the button in front" }
	end
	local line = NoteRules.line(story, built)
	if line == nil then
		return nil
	end
	local done, all = NoteRules.count(story, built)
	local more = MORE[NoteRules.current(story).Id]
	return {
		Words = line,
		More = if more then more(situation, look, story, all - done) else nil,
	}
end

--[[
	The card of one player, or nil when nothing is left to do.
]]
function Module.goal(story: Story, built: NoteRules.Built, look: Look): Goal?
	local situation = look.Situation
	return if situation
		then forNewPlayer(story, built, look, situation)
		else forOthers(story, built, look)
end

return Module
