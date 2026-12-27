--!strict

const MoneyRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/MoneyRules"
)

--[[
	How much petrol somebody gets for their money, and the words of the pump. Money is
	in whole dalers.
]]
local Module = {}

export type Answer = {
	-- What goes into the tank, and what that costs
	Litres: number,
	Cost: number,
	-- Why the pump sells nothing
	No: string?,
	-- What it asks before it takes somebody's last money
	Ask: string?,
}

-- Litres. A tank that takes less than this is full.
const LEAST = 0.5

local function wordsOf(litres: number): string
	return string.format("%g L", math.round(10 * litres) / 10)
end

local function refuse(why: string): Answer
	return { Litres = 0, Cost = 0, No = why }
end

--[[
	Answers somebody who wants a full tank. room is how many litres it still takes, and
	price is for one of them. cash is nil while their save isn't open.
]]
function Module.sell(room: number, price: number, cash: number?): Answer
	if cash == nil then
		return refuse("One moment, please.")
	elseif room < LEAST then
		return refuse("The tank is full.")
	elseif cash <= 0 then
		return refuse(`Not enough money. Petrol costs {price} D a litre.`)
	end
	local cost = math.max(math.round(price * room), 1)
	if cost <= cash then
		return { Litres = room, Cost = cost }
	end
	local litres = cash / price
	local costs, has = MoneyRules.words(cost), MoneyRules.words(cash)
	return {
		Litres = litres,
		Cost = cash,
		Ask = `A full tank costs {costs}, and you have {has}. Press again for {wordsOf(litres)}.`,
	}
end

-- What a buyer reads after a sale.
function Module.describe(answer: Answer): string
	return `{wordsOf(answer.Litres)} of petrol for {MoneyRules.words(answer.Cost)}`
end

return Module
