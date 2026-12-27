--!strict

const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const MapCatalog = require("./MapCatalog")
const Roads = require("./Roads")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)

-- What a piece of road tells about itself at one place
export type RoadHere = {
	-- As in file 03, such as V1, W5 or F1
	Id: string,
	Name: string,
	-- What wheels feel on it without fresh snow, by its name in GripCatalog
	Surface: string,
	-- The way it goes. The loop road goes from the village to the west, and a
	-- lane from the loop road to its farm.
	Way: Vector3,
	-- Studs to the side of its middle line
	Off: number,
}

--[[
	What the map of Frostvik knows about itself, for every system and on both
	sides: its roads and its plots.
]]
local Module = {}

-- The clock lights everything with this tag from dusk till dawn: the lamp's
-- head, which holds its light.
Module.StreetLampTag = "StreetLamp"
-- A petrol pump. The system that sells there finds it by this.
Module.PetrolPumpTag = "PetrolPump"
-- The sign that warns of a moose. Headlights make it shine.
Module.MooseSignTag = "MooseSign"
-- The pane of a window that is lit from dusk on, and what it looks like by day
Module.WindowTag = "LitWindow"
Module.DarkGlass = Color3.fromRGB(92, 108, 124)

local function findRoad(position: Vector3): RoadHere?
	local spot = Roads.find(Vector2.new(position.X, position.Z))
	if not spot then
		return nil
	end
	local ground = GroundCatalog.getById(spot.Piece.Ground)
	assert(ground, `{spot.Piece.Ground} is no ground`)
	return {
		Id = spot.Piece.Id,
		Name = spot.Piece.Name,
		Surface = ground[SeasonSharedService:GetSeason()].Surface,
		Way = Vector3.new(spot.Way.X, 0, spot.Way.Y),
		Off = spot.Off,
	}
end

-- The road under a position, or nil where there is none.
function Module:FindRoad(position: Vector3): RoadHere?
	return findRoad(position)
end

-- Only the way of the road there, for the steering assist.
function Module:GetWay(position: Vector3): Vector3?
	local road = findRoad(position)
	return if road then road.Way else nil
end

function Module:GetPlots(): { MapCatalog.Plot }
	return MapCatalog.Plots
end

local function isWithin(position: Vector3, middle: Vector2, size: Vector2): boolean
	local offset = Vector2.new(position.X, position.Z) - middle
	return math.abs(offset.X) <= size.X / 2 and math.abs(offset.Y) <= size.Y / 2
end

-- The plot at a position, or nil outside all of them.
function Module:FindPlot(position: Vector3): MapCatalog.Plot?
	for _, plot in MapCatalog.Plots do
		if isWithin(position, plot.Middle, plot.Size) then
			return plot
		end
	end
	return nil
end

-- Whether a position is in the village.
function Module:IsInVillage(position: Vector3): boolean
	return isWithin(position, MapCatalog.Village.Middle, MapCatalog.Village.Size)
end

return Module
