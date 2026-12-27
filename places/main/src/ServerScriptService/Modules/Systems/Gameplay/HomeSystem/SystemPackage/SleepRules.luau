--!strict

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)

--[[
	When somebody can sleep in a bed, and until when (file 02, section 4.5). The whole
	server shares one clock, so a night goes by only when everybody sleeps.
]]
local Module = {}

const HOURS = 24
const EVENING = 18
-- °C in the room
const TOO_COLD = 0

-- The hour at which everybody wakes up
Module.Morning = 6

function Module.isBedtime(moment: number): boolean
	local hour = moment % HOURS
	return hour >= EVENING or hour < Module.Morning
end

--[[
	When somebody wakes up who falls asleep at this moment. In the daytime nobody does,
	and that is the same moment.
]]
function Module.wakingTime(moment: number): number
	return if Module.isBedtime(moment) then ClockRules.nextTime(moment, Module.Morning) else moment
end

--[[
	Why nobody can lie down in a bed now, in words for the player, or nil when they can.
	air is how warm the room is, in °C.
]]
function Module.refuse(moment: number, air: number, isTaken: boolean): string?
	if isTaken then
		return "Somebody sleeps in this bed."
	elseif not Module.isBedtime(moment) then
		return "Too early to sleep. Come back after 18:00."
	end
	return if air < TOO_COLD then "Too cold to sleep. Light the stove." else nil
end

--[[
	The few words in small on the button of a bed, or nil. Without a fire the room gets
	cold in a winter night. In summer the house is warm all night (file 06, section 5.3).
]]
function Module.note(
	moment: number,
	season: SeasonSharedService.Season,
	isBurning: boolean
): string?
	local isColdNight = season == "Winter" and Module.isBedtime(moment)
	return if isColdNight and not isBurning then "the stove is out" else nil
end

--[[
	What somebody in bed reads while others are awake, or nil when nobody is.
]]
function Module.waitingWords(inBed: number, everybody: number): string?
	if inBed >= everybody then
		return nil
	end
	return `{inBed} of {everybody} in bed. The night goes by when everybody sleeps. Jump to get up.`
end

return Module
