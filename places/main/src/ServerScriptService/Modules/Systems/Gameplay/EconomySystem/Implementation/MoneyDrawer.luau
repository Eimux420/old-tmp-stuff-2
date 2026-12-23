--!strict

const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const MoneyRules = require("../SystemPackage/MoneyRules")

type Money = MoneyRules.Money

--[[
	What a player's record holds of their money.
]]
local Module: SaveTypes.Drawer<Money> = {
	Record = "Player",
	Name = "money",
	IsAlwaysThere = true,
	Blank = function(): Money
		return { cash = Prices.StartingCash }
	end,
	Problem = function(money: Money): string?
		local cash = money.cash
		-- NaN fails the comparison, whichever way it is written.
		if typeof(cash) == "number" and cash >= 0 and cash < math.huge then
			return nil
		end
		return `its cash is {cash}`
	end,
}

return Module
