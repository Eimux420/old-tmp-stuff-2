--!strict

const CollectionService = game:GetService("CollectionService")

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season

-- Studs. What stands further out than this has been moved away for a season.
const AWAY = 10000

--[[
	Whether the things of a season have come, and those of the other one have
	gone. The server moves them (SeasonThings), and each device looks at what
	has arrived there.
]]
local Module = {}

-- Whether everything that leaves the world with a season has done so.
function Module.areThingsRight(season: Season): boolean
	local others = SeasonSharedService.Tags[SeasonSharedService.other(season)]
	local mine = SeasonSharedService.Tags[season]
	return #CollectionService:GetTagged(others.Things) == 0
		and #CollectionService:GetTagged(mine.Things) >= SeasonSharedService:GetThingCount()
end

-- Whether any part of a model stands on the map, or away from it.
local function hasPart(model: Instance, isAway: boolean): boolean
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and (part.Position.Z > AWAY) == isAway then
			return true
		end
	end
	return false
end

local function areAllAway(tag: string, shouldBeAway: boolean): boolean
	for _, model in CollectionService:GetTagged(tag) do
		if hasPart(model, not shouldBeAway) then
			return false
		end
	end
	return true
end

-- Whether everything that moves far away with a season has done so. What this
-- device has not loaded does not count.
function Module.isFarRight(season: Season): boolean
	local others = SeasonSharedService.Tags[SeasonSharedService.other(season)]
	local mine = SeasonSharedService.Tags[season]
	return areAllAway(others.Far, true) and areAllAway(mine.Far, false)
end

-- How many things of the other season are still on the map.
function Module.countLeft(season: Season): number
	local others = SeasonSharedService.Tags[SeasonSharedService.other(season)]
	local count = 0
	for _, thing in CollectionService:GetTagged(others.Things) do
		if thing:IsDescendantOf(workspace) then
			count += 1
		end
	end
	for _, model in CollectionService:GetTagged(others.Far) do
		if hasPart(model, false) then
			count += 1
		end
	end
	return count
end

return Module
