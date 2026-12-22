--!strict

const Houses =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Houses")
const SeasonTestMap = require("../SeasonTestMap")

const rgb = Color3.fromRGB

const RED = rgb(138, 44, 36)
const HOUSE_COLOURS = {
	RED,
	rgb(214, 174, 92),
	rgb(108, 134, 148),
	rgb(206, 200, 186),
	rgb(98, 118, 88),
	rgb(168, 92, 60),
}

-- Studs from the middle of the street to the middle of a house
const FROM_STREET = 36
const HOUSES = 12

--[[
	The farm yard, and the houses along the village street.
]]
local Module = {}

local function buildStreet(parent: Instance)
	local steps = SeasonTestMap.walk(SeasonTestMap.Paths.VillageStreet, 4)
	for number = 1, HOUSES do
		local pair = math.ceil(number / 2)
		local side = if number % 2 == 0 then 1 else -1
		-- The first pair keeps clear of the loop road.
		local part = 0.16 + 0.8 * (pair - 1) / (HOUSES / 2 - 1)
		local step = steps[math.round(part * (#steps - 1)) + 1]
		local across = side * Vector2.new(-step.Way.Y, step.Way.X)
		local place = SeasonTestMap.toWorld(
			step.Place + across * FROM_STREET,
			SeasonTestMap.getHeight(step.Place + across * FROM_STREET)
		)
		Houses.build(parent, `House{number}`, {
			Size = Vector3.new(28 + 4 * (number % 3), 11 + number % 2 * 2, 21),
			Rise = 8 + number % 3,
			Colour = HOUSE_COLOURS[(number * 5) % #HOUSE_COLOURS + 1],
		}, CFrame.lookAlong(place, Vector3.new(-across.X, 0, -across.Y)))
	end
end

local function onLand(east: number, south: number, way: Vector3): CFrame
	local place = Vector2.new(east, south)
	return CFrame.lookAlong(SeasonTestMap.toWorld(place, SeasonTestMap.getHeight(place)), way)
end

local function buildFarm(parent: Instance)
	Houses.build(parent, "FarmHouse", {
		Size = Vector3.new(34, 12, 22),
		Rise = 9,
		Colour = rgb(214, 174, 92),
	}, onLand(96, 48, -Vector3.zAxis))
	Houses.build(parent, "Barn", {
		Size = Vector3.new(34, 15, 28),
		Rise = 11,
		Colour = RED,
		HasGate = true,
	}, onLand(176, -34, Vector3.zAxis))
	Houses.build(parent, "Shed", {
		Size = Vector3.new(14, 8, 12),
		Rise = 4.5,
		Colour = RED,
		HasGate = true,
	}, onLand(74, -44, Vector3.xAxis))
end

function Module.build(parent: Instance)
	buildFarm(parent)
	buildStreet(parent)
end

return Module
