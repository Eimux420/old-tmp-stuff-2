--!strict

const FuelRules = require("../../SystemPackage/FuelRules")
const MoneyRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/MoneyRules"
)

--[[
	How much petrol somebody gets for their money, and the words of the pump. Money is
	in whole dalers.
]]
local Module = {}

export type Answer = {
	-- What the pump gives, and what that costs
	Litres: number,
	Cost: number,
	-- Why the pump sells nothing
	No: string?,
	-- What it asks before it takes somebody's last money
	Ask: string?,
}

local function refuse(why: string): Answer
	return { Litres = 0, Cost = 0, No = why }
end

--[[
	Answers somebody who wants to fill something, such as the "tank" or the "jerrycan".
	room is how many litres it still takes, and price is for one of them. cash is nil
	while their save isn't open.
]]
function Module.sell(what: string, room: number, price: number, cash: number?): Answer
	if cash == nil then
		return refuse("One moment, please.")
	elseif room < FuelRules.Least then
		return refuse(`The {what} is full.`)
	elseif cash <= 0 then
		return refuse(`Not enough money. Petrol costs {price} D a litre.`)
	end
	local cost = FuelRules.cost(room, price)
	if cost <= cash then
		return { Litres = room, Cost = cost }
	end
	local litres = cash / price
	local costs, has = MoneyRules.words(cost), MoneyRules.words(cash)
	local part = FuelRules.words(litres)
	return {
		Litres = litres,
		Cost = cash,
		Ask = `A full {what} costs {costs}, and you have {has}. Press again for {part}.`,
	}
end

-- What a buyer reads after a sale.
function Module.describe(answer: Answer): string
	return `{FuelRules.words(answer.Litres)} of petrol for {MoneyRules.words(answer.Cost)}`
end

return Module
