--!strict

const MORNING = 4
const AFTERNOON = 12
const EVENING = 18
const NIGHT = 22

--[[
	What the van's radio says about the weather as a player opens their eyes, such
	as "Minus 18 this morning in Frostvik."
]]
local Module = {}

local function nameTime(hour: number): string
	if hour < MORNING or hour >= NIGHT then
		return "tonight"
	elseif hour < AFTERNOON then
		return "this morning"
	elseif hour < EVENING then
		return "this afternoon"
	end
	return "this evening"
end

local function nameAir(air: number): string
	local degrees = math.round(air)
	if degrees == 0 then
		return "Zero degrees"
	end
	return if degrees < 0 then `Minus {-degrees}` else `Plus {degrees}`
end

-- The air is in °C, and the hour goes from 0 to 24.
function Module.write(air: number, hour: number): string
	return `{nameAir(air)} {nameTime(hour)} in Frostvik.`
end

return Module
