--!strict

const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)

const BLUE = Color3.fromRGB(58, 104, 150)
-- Studs west of the middle of the village, and right of the middle of the road
const ALONG = 46
const RIGHT = 9

--[[
	The test car that waits in the village street, until the van takes its place.
]]
local Module = {}

local function add()
	local spot = Roads.at("Loop", MapCatalog.VillageAlong + ALONG)
	local place = Ground.beside(spot, 1, RIGHT) + Vector3.new(0, 0.1, 0)
	local car = buildStandInKettu(BLUE)
	car:PivotTo(CFrame.lookAlong(place, Vector3.new(spot.Way.X, 0, spot.Way.Y)))
	car.Parent = workspace
	VehicleServerService:AddCar(car)
	-- One that falls off the world comes back.
	car.Destroying:Once(add)
end

Module.add = add

return Module
