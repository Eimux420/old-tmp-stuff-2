--!strict

--[[
	What a player reads whose friend has left, and with them the farm that everybody
	was on. nextOwner is the player whose farm comes now, by the name that others
	see, or nil when it is the reader's own. isBack says that the friend is here
	again, and their farm went only to be built anew.
]]
return function(leaver: string, nextOwner: string?, isBack: boolean): string
	local farm = if nextOwner then `{nextOwner}'s farm` else "your own farm"
	local news = if isBack
		then `{leaver} is back, and their farm and van were set up again.`
		else `{leaver} has left.`
	return `{news} Now you are on {farm}.`
end
