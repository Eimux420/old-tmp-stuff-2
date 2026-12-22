--!strict

const Forests = require("./_Forests")
const Lake = require("./_Lake")
const Land = require("./_Land")
const Places = require("./_Places")
const Roadside = require("./_Roadside")
const SeasonServerService = require("../../SystemPackage/SeasonServerService")
const SeasonTestMap = require("../SeasonTestMap")
const Shapes = require("./_Shapes")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const Village = require("./_Village")
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)

-- Seconds of work between two pauses, so the server goes on with the game
const WORK = 0.02

export type Numbers = {
	-- Seconds that building took
	Seconds: number,
	Trees: number,
	Parts: number,
}

--[[
	The map of the season test (file 06, section 13.3), built of plain shapes on
	terrain. It is built once, when somebody asks for it.
]]
local Module = {}

local function newRest(): () -> ()
	local from = os.clock()
	return function()
		if os.clock() - from > WORK then
			task.wait()
			from = os.clock()
		end
	end
end

local function countParts(folder: Instance): number
	local count = 0
	for _, thing in folder:GetDescendants() do
		if thing:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

--[[
	Builds the whole map in winter, and answers with how much that was. The
	seasons turn on it from then on.
]]
function Module.buildAsync(): Numbers
	local from = os.clock()
	local rest = newRest()
	-- A cell may only name a terrain slot that is set. In the game they are set
	-- since the start of the server, and in a spec they are not.
	SeasonServerService:SetSeason("Winter")
	local plan = SeasonTestMap.plan()
	rest()
	Land.build(plan, rest)
	Shapes.makeConeAsync()

	local map = Instance.new("Folder")
	map.Name = "SeasonMap"
	Lake.build(map)
	Village.build(map)
	local stand = Roadside.build(map, plan)
	map.Parent = workspace
	rest()
	Lake.buildIce(map)
	rest()
	local trees = Forests.build(map, plan, rest)

	SeasonServerService:OnLandChange(function(season)
		Roadside.placeStand(stand, season)
	end)
	SeasonServerService:SetPlaces({
		IsOnLake = SeasonTestMap.isOnLake,
		Shore = Places.getShore(),
		Yard = Places.getYard(),
	})
	SeasonServerService:SetSeason("Winter")
	return { Seconds = os.clock() - from, Trees = trees, Parts = countParts(map) }
end

-- Parks the first cars in the farm yard and answers with them.
function Module.addCars(count: number): { Model }
	local yard = Places.getYard()
	local cars: { Model } = {}
	for index = 1, count do
		local car = buildStandInKettu()
		car:PivotTo(yard[index])
		car.Parent = workspace
		VehicleServerService:AddCar(car)
		cars[index] = car
	end
	return cars
end

return Module
