--!strict

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")

--[[
	What the screen says in words to somebody who gets hungry, once for each step on
	the way down. A new player doesn't know where food is, so they read it sooner.
]]
local Module = {}

-- What the player's device knows each time that it looks
export type Look = {
	Stage: Needs.HungerStage,
	-- In %
	Hunger: number,
	IsRookie: boolean,
	-- Whether the words of the last look are on the screen. A warning that matters
	-- more can stand in their place.
	IsShown: boolean,
	-- Since the last look
	Seconds: number,
}

type Step = {
	Words: string,
	-- How long they stay on the screen
	Seconds: number,
	-- Whoever has read them reads them again only after hunger was above this, in %.
	-- That is more than one slice of bread over the line where they come.
	AgainOver: number,
	IsForRookies: boolean?,
}

-- The last step starts here, in %. About two minutes are left then.
const ALMOST_EMPTY = 7
const STEPS: { Step } = {
	{
		Words = "You are hungry. Eat from your bag, or buy bread at Mirja's shop in the village.",
		Seconds = 12,
		AgainOver = 60,
		IsForRookies = true,
	},
	{
		Words = "You are very hungry. You walk slower. Eat something, or buy food at Mirja's shop.",
		Seconds = 12,
		AgainOver = 40,
	},
	-- Until they eat or faint
	{
		Words = "You are about to faint. Eat something now!",
		Seconds = math.huge,
		AgainOver = ALMOST_EMPTY,
	},
}
-- A phone that comes back from another app counts the time away as one look.
const LONGEST_LOOK = 1

-- Which step the player is on, or 0 for somebody who is not hungry
local function stepAt(look: Look): number
	if look.Hunger <= ALMOST_EMPTY then
		return #STEPS
	end
	return if look.Stage == "Starving" then 2 elseif look.Stage == "Hungry" then 1 else 0
end

--[[
	Gives a function that looks at the player a few times a second, and answers with
	the words to have on the screen now, or nil. Words that something else covered
	start again once it is gone. Words that were read come back only after the player
	has eaten well, and not each time that a slice of bread is used up.
]]
function Module.new(): (look: Look) -> string?
	-- How long the words of each step have stood on the screen
	const seconds: { number } = table.create(#STEPS, 0)
	-- The step whose words it gave last, or 0
	local given = 0
	return function(look: Look): string?
		const now = stepAt(look)
		if now < given then
			-- Whoever eats has understood them.
			seconds[given] = STEPS[given].Seconds
		elseif given > 0 then
			seconds[given] = if look.IsShown
				then seconds[given] + math.min(look.Seconds, LONGEST_LOOK)
				else 0
		end
		for number, step in STEPS do
			if look.Hunger > step.AgainOver then
				seconds[number] = 0
			elseif number < now then
				-- The words of a later step say more.
				seconds[number] = step.Seconds
			end
		end
		const step: Step? = STEPS[now]
		if step and seconds[now] < step.Seconds and (look.IsRookie or not step.IsForRookies) then
			given = now
			return step.Words
		end
		given = 0
		return nil
	end
end

return Module
