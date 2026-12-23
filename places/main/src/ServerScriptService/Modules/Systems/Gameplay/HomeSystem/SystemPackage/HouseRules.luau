--!strict

--[[
	How warm the one room of a house is, and what the stove burns. File 02,
	section 7.1, has the numbers. A house is never saved: whoever comes back
	finds it cold, with the stove out.
]]
local Module = {}

export type House = {
	-- °C in the room
	Air: number,
	-- Seconds that the logs in the stove still burn. 0 is a stove that is out.
	Fire: number,
	-- In the woodbox
	Logs: number,
}

export type Answer = {
	-- The house with one more log in its stove, or nil when none went in
	House: House?,
	-- Why not, in words for the player
	No: string?,
}

const COLD_ROOM = 8
const WARM_ROOM = 22
const FULL_WOODBOX = 10

const LOG_SECONDS = 120
const MOST_LOGS = 6

-- The part of the gap that closes every two seconds
const WARMING = 0.1
const COOLING = 0.0055
const GAP_SECONDS = 2
const OPEN_DOOR = 3
-- An empty house is this much warmer than the air outside.
const WALLS = 4

const BESIDE_STOVE = 15

function Module.new(): House
	return { Air = COLD_ROOM, Fire = 0, Logs = FULL_WOODBOX }
end

function Module.isBurning(house: House): boolean
	return house.Fire > 0
end

--[[
	The house some seconds later. One long step gives the same as many short
	ones while the fire stays as it is.
]]
function Module.step(house: House, outside: number, isDoorOpen: boolean, seconds: number): House
	local target, part, times = outside + WALLS, COOLING, if isDoorOpen then OPEN_DOOR else 1
	if Module.isBurning(house) then
		-- A summer day can be warmer than the fire makes the room.
		target, part, times = math.max(WARM_ROOM, target), WARMING, 1
	end
	local left = (1 - part) ^ (times * seconds / GAP_SECONDS)
	return {
		Air = target + (house.Air - target) * left,
		Fire = math.max(house.Fire - seconds, 0),
		Logs = house.Logs,
	}
end

--[[
	One log from the woodbox into the stove. The first one lights it.
]]
function Module.addLog(house: House): Answer
	if house.Fire + LOG_SECONDS > MOST_LOGS * LOG_SECONDS then
		return { No = "The stove is full." }
	elseif house.Logs < 1 then
		return { No = "The woodbox is empty. There are new logs in the morning." }
	end
	return {
		House = { Air = house.Air, Fire = house.Fire + LOG_SECONDS, Logs = house.Logs - 1 },
	}
end

function Module.refill(house: House): House
	return { Air = house.Air, Fire = house.Fire, Logs = FULL_WOODBOX }
end

--[[
	What the body meets in the room, in °C, for Shared/Sim/Needs.
]]
function Module.exposure(house: House, isBesideStove: boolean): number
	return house.Air + (if isBesideStove and Module.isBurning(house) then BESIDE_STOVE else 0)
end

return Module
