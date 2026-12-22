--!strict

const CollectionService = game:GetService("CollectionService")

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season

-- Studs. What stands further out than this has been moved away for a season.
const AWAY = 10000

--[[
	Whether the things of a season have come to this device, and those of the
	other one have gone (SeasonThings moves them on the server).
]]
local Module = {}

-- Whether everything that leaves the world with a season has done so.
function Module.areThingsRight(season: Season): boolean
	local others = SeasonSharedService.Tags[SeasonSharedService.other(season)]
	local mine = SeasonSharedService.Tags[season]
	return #CollectionService:GetTagged(others.Things) == 0
		and #CollectionService:GetTagged(mine.Things) >= SeasonSharedService:GetThingCount()
end

local function areAllAway(tag: string, shouldBeAway: boolean): boolean
	for _, model in CollectionService:GetTagged(tag) do
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and (part.Position.Z > AWAY) ~= shouldBeAway then
				return false
			end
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

return Module
