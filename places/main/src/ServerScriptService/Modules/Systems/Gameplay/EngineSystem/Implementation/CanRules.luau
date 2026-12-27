--!strict

const FuelRules = require("../SystemPackage/FuelRules")
const MoneyRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/MoneyRules"
)
const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

--[[
	A jerrycan: how much petrol is in it, what it weighs, what goes from it into a tank,
	and the words for that. The server and the players' devices both ask here, so a
	button says what the server does.
]]
local Module = {}

export type Pouring = {
	-- What goes into the tank, and what stays in the can
	Litres: number,
	Left: number,
	-- Why nothing goes in
	No: string?,
}

-- What a button says to somebody who holds a can
export type Button = {
	Text: string,
	Note: string,
	-- Whether a press does it now. If not, Note says why.
	IsReady: boolean,
}

-- Its type in Data/Parts, and the key of its petrol in Data/PartValues
Module.Type = "jerrycan"
const FUEL = "fuel"
const VALUE = (PartValues.ByType[Module.Type] :: { [string]: PartValues.Value })[FUEL]

-- Litres in a full one
Module.Size = VALUE.Max

-- The attribute of its model that tells the devices how many litres are in it
Module.Attribute = "Litres"

-- What the ids of the uses at a petrol cap and at a petrol pump begin with
Module.PourUse = "pour"
Module.FillUse = "fillcan"
-- What their buttons say
Module.PourText = "Pour in petrol"
Module.FillText = "Fill the jerrycan"

-- kg of the can itself, and of a litre of petrol
const CAN, LITRE = 2, 0.75
-- With fewer litres than this it is empty.
const DROPS = 0.05

const EMPTY = "The jerrycan is empty"

--[[
	The litres in the can of this record.
]]
function Module.read(record: Types.PartRecord): number
	return (if record.x then record.x[FUEL] else nil) or VALUE.Default
end

--[[
	What the record of a can with so many litres holds in its x.
]]
function Module.toValues(litres: number): { [string]: number }
	return { [FUEL] = math.round(100 * litres) / 100 }
end

--[[
	How much is in a can, in small on its button.
]]
function Module.describe(litres: number): string
	return if litres < DROPS then "empty" else FuelRules.words(litres)
end

function Module.weigh(litres: number): number
	return CAN + LITRE * litres
end

--[[
	What comes of pouring a can with so many litres into a tank that has fuel in it.
]]
function Module.pour(litres: number, fuel: number): Pouring
	local room = FuelRules.Tank - fuel
	if litres < DROPS then
		return { Litres = 0, Left = litres, No = EMPTY }
	elseif room < FuelRules.Least then
		return { Litres = 0, Left = litres, No = "The tank is full" }
	end
	local poured = math.min(litres, room)
	return { Litres = poured, Left = litres - poured }
end

-- What a player reads after pouring.
function Module.tell(pouring: Pouring): string
	local rest = if pouring.Left < DROPS
		then EMPTY
		else `{FuelRules.words(pouring.Left)} are left in the jerrycan`
	return `Poured in {FuelRules.words(pouring.Litres)}. {rest}`
end

--[[
	The button at the petrol cap of a van with fuel in its tank. There is none for an
	empty can.
]]
function Module.atVan(litres: number, fuel: number): Button?
	if litres < DROPS then
		return nil
	end
	local isReady = Module.pour(litres, fuel).No == nil
	return {
		Text = Module.PourText,
		Note = if isReady then Module.describe(litres) else "the tank is full",
		IsReady = isReady,
	}
end

--[[
	The button at a petrol pump. price is for a litre.
]]
function Module.atPump(litres: number, price: number): Button
	local room = Module.Size - litres
	local isReady = room >= FuelRules.Least
	local cost = MoneyRules.words(FuelRules.cost(room, price))
	return {
		Text = Module.FillText,
		Note = if isReady then `{FuelRules.words(room)} for {cost}` else "it is full",
		IsReady = isReady,
	}
end

return Module
