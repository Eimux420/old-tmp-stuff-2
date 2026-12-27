--!strict

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

--[[
	What each food and drink does, from file 02, section 6.1. What it costs is in
	Data/Prices, under the same id. The ids are in players' saves, so they stay as
	they are.
]]
local Module = {}

export type Food = {
	Id: string,
	-- As it stands on a button, such as "meat pie"
	Name: string,
	Price: number, -- in daler
	IsDrink: boolean,
	-- How often somebody can eat from one
	Portions: number,
	-- What one portion gives, in % of a bar
	Gains: { Warmth: number?, Hunger: number? },
	Buff: Needs.Buff?,
	BuffSeconds: number?,
}

-- What a new player has in the backpack at the start
Module.First = "rye_bread"

const MINUTE = 60

local function food(
	id: string,
	name: string,
	portions: number,
	gains: { Warmth: number?, Hunger: number? }
): Food
	local item = Prices.Items[id]
	assert(item, `{id} has no price`)
	return {
		Id = id,
		Name = name,
		Price = item.Price,
		IsDrink = item.Kind == "Drink",
		Portions = portions,
		Gains = gains,
	}
end

local function withBuff(plain: Food, buff: Needs.Buff, minutes: number): Food
	plain.Buff, plain.BuffSeconds = buff, minutes * MINUTE
	return plain
end

-- As they stand on Mirja's counter, from left to right
Module.List = {
	food("rye_bread", "rye bread", 4, { Hunger = 12 }),
	withBuff(food("meat_pie", "meat pie", 1, { Hunger = 45, Warmth = 20 }), "WellFed", 6),
	food("cinnamon_bun", "cinnamon bun", 1, { Hunger = 15 }),
	withBuff(food("coffee_cup", "coffee", 1, { Warmth = 10 }), "WarmDrink", 3),
} :: { Food }

const BY_ID: { [string]: Food? } = {}
for _, one in Module.List do
	BY_ID[one.Id] = one
end

-- The food with this id, or nil for something that nobody can eat.
function Module.getById(id: string): Food?
	return BY_ID[id]
end

--[[
	The food's name as it stands on its own, such as "Meat pie".
]]
function Module.titleOf(one: Food): string
	return string.upper(string.sub(one.Name, 1, 1)) .. string.sub(one.Name, 2)
end

--[[
	The food's name where there is little room, such as "bread".
]]
function Module.shortOf(one: Food): string
	return string.match(one.Name, "%a+$") or one.Name
end

--[[
	How much of a food there is, in words: "3 slices" of a bread, or "2 left".
]]
function Module.leftOf(one: Food, count: number): string
	if one.Portions == 1 then
		return `{count} left`
	end
	return if count == 1 then "1 slice" else `{count} slices`
end

--[[
	What a player does who has this in their mouth.
]]
function Module.doingWith(one: Food): string
	return if one.IsDrink then "Drinking" else "Eating"
end

return Module
