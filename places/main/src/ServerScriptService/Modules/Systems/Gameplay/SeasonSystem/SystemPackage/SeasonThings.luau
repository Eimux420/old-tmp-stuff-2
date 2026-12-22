--!strict

const CollectionService = game:GetService("CollectionService")
const ServerStorage = game:GetService("ServerStorage")

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season

-- Far outside every map, and beside it. Roblox destroys what falls too deep.
const AWAY = CFrame.new(0, 0, 30000)

--[[
	The things of the map that belong to one season, by their tags
	(SeasonSharedService.Tags): the ice, the snowbanks, the snow on the roofs,
	and the trees.
]]
local Module = {}

-- Where things out of the world wait
local store: Folder? = nil
local homes: { [Instance]: Instance } = {}
local isAway: { [PVInstance]: boolean? } = {}

local function getStore(): Folder
	if store then
		return store
	end
	local new = Instance.new("Folder")
	new.Name = "OtherSeason"
	new.Parent = ServerStorage
	store = new
	return new
end

local function takeOut(thing: Instance)
	local waiting = getStore()
	local home = thing.Parent
	if home and home ~= waiting then
		homes[thing] = home
		thing.Parent = waiting
	end
end

local function putBack(thing: Instance)
	local home = homes[thing]
	if home then
		homes[thing] = nil
		thing.Parent = home
	end
end

local function sendAway(thing: PVInstance)
	if not isAway[thing] then
		isAway[thing] = true
		thing:PivotTo(AWAY * thing:GetPivot())
	end
end

local function bringBack(thing: PVInstance)
	if isAway[thing] then
		isAway[thing] = nil
		thing:PivotTo(AWAY:Inverse() * thing:GetPivot())
	end
end

local function forEachFar(tag: string, action: (thing: PVInstance) -> ())
	for _, thing in CollectionService:GetTagged(tag) do
		if thing:IsA("PVInstance") then
			action(thing)
		end
	end
end

--[[
	Brings the things of a season into the world and takes those of the other
	one out of it. Things that are right already stay as they are, so call it
	again after adding some. Answers how many things with the season's Things
	tag are in the world then.
]]
function Module.show(season: Season): number
	local mine = SeasonSharedService.Tags[season]
	local others = SeasonSharedService.Tags[SeasonSharedService.other(season)]
	for _, thing in CollectionService:GetTagged(others.Things) do
		takeOut(thing)
	end
	local things = CollectionService:GetTagged(mine.Things)
	for _, thing in things do
		putBack(thing)
	end
	forEachFar(others.Far, sendAway)
	forEachFar(mine.Far, bringBack)
	return #things
end

-- Forgets a thing that is about to be destroyed.
function Module.forget(thing: Instance)
	homes[thing] = nil
	if thing:IsA("PVInstance") then
		isAway[thing] = nil
	end
end

return Module
