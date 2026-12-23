--!strict

const MoneyRules = require("./MoneyRules")

--[[
	Whether a shop sells, and what it says when it doesn't.
]]
local Module = {}

export type Answer = {
	-- The place on the counter where the thing goes, or nil for no sale
	Spot: number?,
	-- Why not, in words for the player. Without a spot and without a word there
	-- was nothing to answer.
	No: string?,
}

--[[
	Answers a player who wants something at this price. cash is nil while their
	save isn't open. isTaken says for each place on the counter whether
	something still stands there.
]]
function Module.sell(price: number, cash: number?, isTaken: { boolean }): Answer
	if cash == nil then
		return { No = "One moment, please." }
	elseif MoneyRules.pay(cash, price) == nil then
		local costs, has = MoneyRules.words(price), MoneyRules.words(cash)
		return { No = `Not enough money. It costs {costs}, and you have {has}.` }
	end
	local spot = table.find(isTaken, false)
	return if spot
		then { Spot = spot }
		else { No = "The counter is full. Carry something out first." }
end

return Module
