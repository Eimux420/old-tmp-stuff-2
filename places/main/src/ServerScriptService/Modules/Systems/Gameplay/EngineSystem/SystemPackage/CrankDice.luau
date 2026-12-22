--!strict

const LAST_SEED = 2 ^ 31 - 1

--[[
	The luck of each crank. The server and the driver's own device roll the same
	numbers because they start from the same seed, so the engine catches on both
	without waiting for a message between them.
]]
local Module = {}

local Dice = {}
Dice.__index = Dice

export type CrankDice = typeof(setmetatable(
	{} :: {
		-- What the next crank rolls from.
		Seed: number,
		_Random: Random,
	},
	Dice
))

function Module.new(seed: number): CrankDice
	return setmetatable({ Seed = seed, _Random = Random.new(seed) }, Dice)
end

--[[
	Picks up fresh dice, once for each press of Start. The seed of the crank
	after it comes off them first, so it stays the same however long this crank
	takes.
]]
function Dice.StartCrank(self: CrankDice)
	self._Random = Random.new(self.Seed)
	self.Seed = self._Random:NextInteger(1, LAST_SEED)
end

function Dice.Roll(self: CrankDice, chance: number): boolean
	return self._Random:NextNumber() < chance
end

return Module
