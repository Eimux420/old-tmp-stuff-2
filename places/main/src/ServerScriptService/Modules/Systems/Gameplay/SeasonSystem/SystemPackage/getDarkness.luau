--!strict

const SeasonSharedService = require("./SeasonSharedService")

--[[
	How dark a screen is during the fade, from 0 to 1. Both times are seconds
	after midnight: now, and when this device had the new season ready. While it
	isn't ready the screen stays dark.
]]
local function getDarkness(now: number, readyAt: number?): number
	local fadeOut = SeasonSharedService.FadeOut
	if now < fadeOut or not readyAt then
		return math.clamp(now / fadeOut, 0, 1)
	end
	local back = math.max(readyAt, fadeOut + SeasonSharedService.Dark)
	return 1 - math.clamp((now - back) / SeasonSharedService.FadeIn, 0, 1)
end

return getDarkness
