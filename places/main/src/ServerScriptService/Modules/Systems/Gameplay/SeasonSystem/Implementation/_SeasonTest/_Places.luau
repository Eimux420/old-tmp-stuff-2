--!strict

const SeasonTestMap = require("../SeasonTestMap")

-- Studs between two places for people on the shore, and how far they are from
-- the edge of the water
const SHORE_STEP = 10
const FROM_WATER = 17
const YARD_CARS = { 90, 101, 112, 123 }

-- Studs that the car rolls on a ride, and more than its own length behind it
const ROLL = 24
-- The path that shows each kind of ground, and the part of it to ride on
const RIDE_PATHS = {
	{ Ground = "LoopRoad", Path = "LoopRoad", Part = 0.5 },
	{ Ground = "Lane", Path = "YardDrive", Part = 0.4 },
	{
		Ground = "MuddyLane",
		Path = "FarmLane",
		Part = (SeasonTestMap.MuddyFrom + SeasonTestMap.MuddyTo) / 2,
	},
	{ Ground = "DerelictLane", Path = "DerelictLane", Part = 0.4 },
	{ Ground = "BogTrack", Path = "BogTrack", Part = 0.45 },
	{ Ground = "GravelTrack", Path = "GravelTrack", Part = 0.5 },
	{ Ground = "VillageStreet", Path = "VillageStreet", Part = 0.5 },
	{ Ground = "FactoryRoad", Path = "FactoryRoad", Part = 0.5 },
}
-- Open ground without a tree or a house
const RIDE_FIELDS = {
	{ Ground = "Field", Place = Vector2.new(210, 380), Way = Vector2.yAxis },
	{ Ground = "Bog", Place = Vector2.new(560, -560), Way = Vector2.xAxis },
	{ Ground = "Shore", Place = Vector2.new(-18, -680), Way = Vector2.yAxis },
}

export type Ride = {
	-- The ground's id in GroundCatalog
	Ground: string,
	Place: Vector2,
	Way: Vector2,
}

--[[
	Where the turn puts people and cars that were on the lake, and where the
	test's car feels each kind of ground.
]]
local Module = {}

Module.Roll = ROLL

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

-- A short ride over every kind of ground but the forest floor, where the trees
-- leave no room for a car.
function Module.getRides(): { Ride }
	local rides: { Ride } = {}
	for _, ride in RIDE_PATHS do
		local steps = SeasonTestMap.walk(SeasonTestMap.Paths[ride.Path], 4)
		local first = math.round(ride.Part * #steps)
		local from, to = steps[first].Place, steps[first + ROLL / 4].Place
		table.insert(rides, { Ground = ride.Ground, Place = from, Way = (to - from).Unit })
	end
	for _, ride in RIDE_FIELDS do
		table.insert(rides, ride)
	end
	return rides
end

-- Where a car stands for the start of a ride.
function Module.getRideStart(ride: Ride): CFrame
	return standAt(ride.Place.X, ride.Place.Y, Vector3.new(ride.Way.X, 0, ride.Way.Y))
end

return Module
