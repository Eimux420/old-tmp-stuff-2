--!strict

const CollectionService = game:GetService("CollectionService")

const ClosedRoads = require("@self/_ClosedRoads")
const Forest = require("@self/_Forest")
const Land = require("@self/_Land")
const Roadside = require("@self/_Roadside")
const Rocks = require("@self/_Rocks")
const SeasonServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonServerService"
)
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Shapes = require("../SystemPackage/Shapes")
const Signs = require("@self/_Signs")
const TestGrounds = require("@self/_TestGrounds")
const Village = require("@self/_Village")
const Woodpile = require("@self/_Woodpile")
const Yards = require("@self/_Yards")
const newRest = require("../SystemPackage/newRest")

-- The pieces of land that hold the village. They are there before the first
-- player comes.
const FIRST = 12

--[[
	Builds the map of Frostvik from the tables in MapCatalog when the game
	starts (docs/specs/grey-map.md).
]]
local Module = {}

local map: Folder

-- Phase 1 has no summer, so the season test's turn leaves this map alone. Its
-- thousands of trees would make every turn twice as slow.
local function keepWinter()
	for _, tag in SeasonSharedService.Tags.Winter do
		for _, thing in CollectionService:GetTagged(tag) do
			if thing:IsDescendantOf(map) then
				thing:RemoveTag(tag)
			end
		end
	end
end

local function buildAsync()
	local from = os.clock()
	local rest = newRest()
	Signs.build(map)
	TestGrounds.build(map)
	Shapes.makeConeAsync()
	Village.build(map)
	-- The board has jobs for both.
	Woodpile.build(map)
	rest()
	Land.write(FIRST + 1, math.huge, rest)
	Land.layIce(map)
	rest()
	Roadside.build(map)
	ClosedRoads.build(map)
	Rocks.build(map)
	rest()
	Yards.build(map)
	rest()
	local trees = Forest.build(map, rest)
	keepWinter()
	print(
		string.format(
			"[Map] built in %.1f s: %d pieces of land, %d trees, %d things",
			os.clock() - from,
			#Land.getTiles(),
			trees,
			#map:GetDescendants()
		)
	)
end

function Module:Init()
	-- The terrain can only be painted with slots that have a look.
	SeasonServerService:SetSeason("Winter")
	map = Shapes.folder(workspace, "Map")
	Land.write(1, FIRST, function() end)
	Land.buildWalls(map)
end

function Module:Start()
	task.spawn(buildAsync)
end

return Module
