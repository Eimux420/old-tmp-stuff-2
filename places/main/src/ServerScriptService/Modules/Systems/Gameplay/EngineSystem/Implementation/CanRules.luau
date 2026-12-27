--!strict

const FuelRules = require("../SystemPackage/FuelRules")
const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

--[[
	A jerrycan: how much petrol is in it, what it weighs, and the words for that.
]]
local Module = {}

-- Its type in Data/Parts, and the key of its petrol in Data/PartValues
Module.Type = "jerrycan"
const FUEL = "fuel"
const VALUE = (PartValues.ByType[Module.Type] :: { [string]: PartValues.Value })[FUEL]

-- Litres in a full one
Module.Size = VALUE.Max

-- kg of the can itself, and of a litre of petrol
const CAN, LITRE = 2, 0.75
-- With fewer litres than this it is empty.
const DROPS = 0.05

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
	return { [FUEL] = litres }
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

return Module
