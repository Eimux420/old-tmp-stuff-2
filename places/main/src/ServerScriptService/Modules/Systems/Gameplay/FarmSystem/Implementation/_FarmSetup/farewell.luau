--!strict

--[[
	What a player reads whose friend has left, and with them the farm that everybody
	was on. nextOwner is the player whose farm comes now, by the name that others
	see, or nil when it is the reader's own.
]]
return function(leaver: string, nextOwner: string?): string
	local farm = if nextOwner then `{nextOwner}'s farm` else "your own farm"
	return `{leaver} has left. Now you are on {farm}.`
end
