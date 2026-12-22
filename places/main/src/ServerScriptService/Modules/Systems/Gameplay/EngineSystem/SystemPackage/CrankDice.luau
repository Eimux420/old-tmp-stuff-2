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
		_HasRolled: boolean,
	},
	Dice
))

function Module.new(seed: number): CrankDice
	return setmetatable({ Seed = seed, _Random = Random.new(seed), _HasRolled = false }, Dice)
end

--[[
	Picks up fresh dice, once for each press of Start.
]]
function Dice.StartCrank(self: CrankDice)
	self._Random = Random.new(self.Seed)
	self._HasRolled = false
end

--[[
	The seed of the next crank comes off the dice before the first roll, so it
	stays the same however long this crank takes. A press too short to roll uses
	no seed up. The driver's device knows the luck ahead, and a cheater could
	skip to a lucky crank for free.
]]
function Dice.Roll(self: CrankDice, chance: number): boolean
	if not self._HasRolled then
		self._HasRolled = true
		self.Seed = self._Random:NextInteger(1, LAST_SEED)
	end
	return self._Random:NextNumber() < chance
end

return Module
