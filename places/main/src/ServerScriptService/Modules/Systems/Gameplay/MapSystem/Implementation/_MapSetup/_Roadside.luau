--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const FinishedBanks = require("./_FinishedBanks")
const Ground = require("./_Ground")
const MapCatalog = require("../../SystemPackage/MapCatalog")
const Roads = require("../../SystemPackage/Roads")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes = require("../../SystemPackage/Shapes")
const Woodpile = require("./_Woodpile")

const Material = Enum.Material
const rgb = Color3.fromRGB

const SNOW = rgb(236, 242, 249)
const POLE = rgb(206, 74, 38)
const BAND = rgb(250, 246, 220)

const SEED = 78
const BANK_STEP = 20
-- Two banks overlap, so no gap shows in a bend.
const BANK_LENGTH = BANK_STEP + 3
const WIDEST_BANK = 6.4
const POLE_STEP = 100
const POLE_HEIGHT = 6
-- How near another road or a plot is asked about
const FREE = 12

--[[
	What stands beside the roads outside the village: the soft banks of
	ploughed snow, and the poles that show where the road goes when it snows.
]]
local Module = {}

local function isFree(position: Vector3, road: string): boolean
	local place = Vector2.new(position.X, position.Z)
	for _, plot in MapCatalog.Plots do
		local offset = place - plot.Middle
		if
			math.abs(offset.X) < plot.Size.X / 2 + FREE
			and math.abs(offset.Y) < plot.Size.Y / 2 + FREE
		then
			return false
		end
	end
	local other = Roads.find(place, FREE)
	return not other or other.Road == road
end

local function eachSide(road: string, gap: number, build: (Roads.Spot, side: number) -> ())
	for along = gap / 2, Roads.getLength(road), gap do
		local spot = Roads.at(road, along)
		if spot.Piece.Ground ~= "VillageStreet" then
			build(spot, -1)
			build(spot, 1)
		end
	end
end

-- A marker pole with its foot at place
function Module.buildPole(parent: Instance, place: Vector3)
	local foot = CFrame.new(place)
	local finished = Finished.put({ Name = "marker_pole", At = foot, Parent = parent })
	if finished then
		for _, part in finished:GetChildren() do
			if part:IsA("BasePart") then
				part.CastShadow = false
			end
		end
		return
	end
	local band = foot * CFrame.new(0, POLE_HEIGHT - 1.4, 0)
	for _, part in
		{
			Shapes.post(parent, "Pole", POLE_HEIGHT, 0.5, foot, POLE),
			Shapes.post(parent, "Band", 0.8, 0.6, band, BAND, Material.Neon),
		}
	do
		-- It bends away under a car.
		part.CanCollide = false
		part.CastShadow = false
	end
end

-- Whether a bank of this width may lie beside a road. One that only reaches into a
-- lane hides where it begins too.
local function isFreeForBank(spot: Roads.Spot, side: number, width: number): boolean
	local place = Ground.beside(spot, side, (spot.Piece.Width + width) / 2 - 0.6)
	local reach = BANK_LENGTH / 2 * Vector3.new(spot.Way.X, 0, spot.Way.Y)
	return spot.Piece.Ground ~= "VillageStreet"
		and not Woodpile.covers(Vector2.new(place.X, place.Z))
		and isFree(place, spot.Road)
		and isFree(place - reach, spot.Road)
		and isFree(place + reach, spot.Road)
end

local function buildPlainBanks(parent: Instance, random: Random)
	for _, road in MapCatalog.Roads do
		eachSide(road.Id, BANK_STEP, function(spot, side)
			local width = random:NextNumber(4.4, WIDEST_BANK)
			if isFreeForBank(spot, side, width) then
				local place = Ground.beside(spot, side, (spot.Piece.Width + width) / 2 - 0.6)
				local bank = Shapes.bar(
					parent,
					"Snowbank",
					BANK_LENGTH,
					width,
					CFrame.lookAlong(
						place - Vector3.new(0, 0.18 * width, 0),
						Vector3.new(spot.Way.X, 0, spot.Way.Y)
					) * CFrame.Angles(0, math.pi / 2, 0),
					SNOW,
					Material.Snow
				)
				-- A car that drives onto a hard one hangs on it with its wheels in
				-- the air.
				bank.CanCollide = false
				bank.CanQuery = false
				bank.CastShadow = false
			end
		end)
	end
end

function Module.build(parent: Instance)
	local random = Random.new(SEED)
	local banks = Shapes.folder(parent, "Snowbanks")
	local poles = Shapes.folder(parent, "RoadPoles")
	if FinishedBanks.has() then
		FinishedBanks.build(banks, random, function(spot, side)
			return isFreeForBank(spot, side, WIDEST_BANK)
		end)
	else
		buildPlainBanks(banks, random)
	end
	for _, road in MapCatalog.Roads do
		eachSide(road.Id, POLE_STEP, function(spot, side)
			local place = Ground.beside(spot, side, spot.Piece.Width / 2 + 3)
			if isFree(place, road.Id) then
				Module.buildPole(poles, place)
			end
		end)
	end
	banks:AddTag(SeasonSharedService.Tags.Winter.Things)
end

return Module
