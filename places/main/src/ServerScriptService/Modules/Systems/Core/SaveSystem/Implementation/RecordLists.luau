--!strict

const HttpService = game:GetService("HttpService")

-- Numbers in a record are saved with two decimals (file 04, section 6). The
-- live record keeps all of them.
const ROUNDING = 100

--[[
	What the drawers for parts and for vehicles have in common. Both hold a
	list of records with an id and extra values.
]]
local Module = {}

-- NaN fails both comparisons.
function Module.isBetween(value: unknown, min: number, max: number): boolean
	return typeof(value) == "number" and value >= min and value <= max
end

function Module.isFinite(value: unknown): boolean
	return typeof(value) == "number" and math.abs(value) < math.huge
end

function Module.isWhole(value: number): boolean
	return value % 1 == 0
end

function Module.rounded(value: number): number
	return math.round(value * ROUNDING) / ROUNDING
end

--[[
	A list without holes. After list[3] = nil, JSON would drop every record
	from the fourth on.
]]
function Module.withoutHoles<T>(list: { T }): { T }
	local dense = {}
	for _, item in list do
		table.insert(dense, item)
	end
	return dense
end

--[[
	The first record with each id. The others would be free copies.
]]
function Module.withoutCopies<T>(list: { T }, idOf: (item: T) -> string, notes: { string }): { T }
	local kept = {}
	local seen: { [string]: boolean? } = {}
	for _, item in list do
		local id = idOf(item)
		if seen[id] then
			table.insert(notes, `took out a second {id}: {HttpService:JSONEncode(item)}`)
		else
			seen[id] = true
			table.insert(kept, item)
		end
	end
	return kept
end

--[[
	Moves extra values into their ranges. One that can't be moved goes, and its
	owner has the value of a new one there.
]]
function Module.mendValues(
	owner: string,
	values: { [string]: number },
	nearestTo: (key: string, value: number) -> number?,
	notes: { string }
): { [string]: number }
	local kept: { [string]: number } = {}
	for key, value in values do
		local nearest = nearestTo(key, value)
		if nearest ~= value then
			table.insert(notes, `{owner} had {key} = {value}, now {nearest or "as new"}`)
		end
		if nearest then
			kept[key] = nearest
		end
	end
	return kept
end

return Module
