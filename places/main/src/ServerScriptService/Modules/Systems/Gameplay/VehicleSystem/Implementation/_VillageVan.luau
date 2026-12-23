--!strict

const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const VehicleServerService = require("../SystemPackage/VehicleServerService")
const buildStandInValko = require("./buildStandInValko")

-- Studs from the middle of the road, on the right side for somebody who drives
-- west. The driver's door is on the side where players start.
const RIGHT = 9
-- A car is parked further down the street. The van stands a bit before the place
-- where players start and is turned towards the road, so full gas and no
-- steering takes it past that car.
const BEFORE = 14
const TURNED = CFrame.Angles(0, math.rad(15), 0)

--[[
	The Valko that waits in the village street where players start. It stays there
	until the farms have vans of their own.
]]
local Module = {}

local function add()
	local spot = Roads.at("Loop", MapCatalog.VillageAlong - BEFORE)
	local place = spot.Place + RIGHT * Vector2.new(-spot.Way.Y, spot.Way.X)
	local van = buildStandInValko()
	van:PivotTo(
		CFrame.lookAlong(
			Vector3.new(place.X, MapCatalog.VillageHeight + 0.1, place.Y),
			Vector3.new(spot.Way.X, 0, spot.Way.Y)
		) * TURNED
	)
	van.Parent = workspace
	VehicleServerService:AddCar(van)
	-- One that falls off the world comes back.
	van.Destroying:Once(add)
end

function Module:Start()
	add()
end

return Module
