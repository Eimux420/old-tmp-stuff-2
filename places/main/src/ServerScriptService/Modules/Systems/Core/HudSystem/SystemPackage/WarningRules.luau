--!strict

--[[
	Which one of the warnings is on the screen. There is only ever one, so that
	a player reads the one that matters (file 02, section 13).
]]
local Module = {}

export type Kind =
	"Down" -- you can't go on
	| "CrewDown" -- a friend can't
	| "Refusal" -- why what you just tried doesn't work
	| "Weather"
	| "Hunger"
	| "Saving" -- your farm is not being saved
	| "PullOver"
	| "Frozen" -- something you have froze
	| "News" -- nothing is wrong, but something is different now

export type Warning = {
	-- A second one with the same id takes the first one's place.
	Id: string,
	Kind: Kind,
	Words: string,
	-- When it goes by itself. Without it, it stays until somebody ends it.
	Ends: number?,
}

-- The higher, the more important. A refusal answers a press and is over in a
-- few seconds, so it covers what may stand there for minutes. The one about saving
-- can stand there all day, and nobody should faint behind it without a word.
const RANKS: { [Kind]: number } = {
	Down = 9,
	CrewDown = 8,
	Refusal = 7,
	Weather = 6,
	Hunger = 5,
	Saving = 4,
	PullOver = 3,
	Frozen = 2,
	News = 1,
}

local function isOver(warning: Warning, now: number): boolean
	return warning.Ends ~= nil and warning.Ends <= now
end

--[[
	The warning to show now. The list is from the oldest to the newest.
]]
function Module.pick(warnings: { Warning }, now: number): Warning?
	local best: Warning? = nil
	for _, warning in warnings do
		if
			not isOver(warning, now) and (best == nil or RANKS[warning.Kind] >= RANKS[best.Kind])
		then
			best = warning
		end
	end
	return best
end

--[[
	The list without the warning that has this id.
]]
function Module.without(warnings: { Warning }, id: string): { Warning }
	local rest = {}
	for _, warning in warnings do
		if warning.Id ~= id then
			table.insert(rest, warning)
		end
	end
	return rest
end

--[[
	The list with a new warning, and without those that are over.
]]
function Module.add(warnings: { Warning }, new: Warning, now: number): { Warning }
	local list = {}
	for _, warning in Module.without(warnings, new.Id) do
		if not isOver(warning, now) then
			table.insert(list, warning)
		end
	end
	-- A Vide source tells everybody again about a table that it has already, unless
	-- the table is frozen. The warning would be pressed on again at every look.
	table.insert(list, table.freeze(new))
	return list
end

return Module
