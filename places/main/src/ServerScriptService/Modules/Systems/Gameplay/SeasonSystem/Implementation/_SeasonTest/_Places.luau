--!strict

const SeasonTestMap = require("../SeasonTestMap")

-- Studs between two places for people on the shore, and how far they are from
-- the edge of the water
const SHORE_STEP = 10
const FROM_WATER = 17
const YARD_CARS = { 90, 101, 112, 123 }

--[[
	Where the turn puts people and cars that were on the lake.
]]
local Module = {}

local function standAt(east: number, south: number, way: Vector3): CFrame
	local place = Vector2.new(east, south)
	return CFrame.lookAlong(SeasonTestMap.toWorld(place, SeasonTestMap.getHeight(place)), way)
end

-- Along the whole shore, with a view over the lake. The jetty and the ramp
-- stay free.
function Module.getShore(): { CFrame }
	local spots: { CFrame } = {}
	local edge = SeasonTestMap.Half - 60
	for south = -edge, edge, SHORE_STEP do
		if south < SeasonTestMap.Jetty.From.Y - 6 or south > SeasonTestMap.Ramp.To.Y + 6 then
			local east = SeasonTestMap.getShore(south) + FROM_WATER
			table.insert(spots, standAt(east, south, -Vector3.xAxis))
		end
	end
	return spots
end

-- In a row in the farm yard, with their noses to the drive.
function Module.getYard(): { CFrame }
	local spots: { CFrame } = {}
	for _, east in YARD_CARS do
		table.insert(spots, standAt(east, -12, Vector3.zAxis))
	end
	return spots
end

return Module
