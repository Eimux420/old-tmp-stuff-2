--!strict

const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

const RecordLists = require("./RecordLists")
const SaveTypes = require("../SystemPackage/SaveTypes")

type PartRecord = Types.PartRecord

const NEW_QUALITY = 1
const BEST_QUALITY = 2
-- X, Y and Z, and perhaps how far it is turned
const POSITION_LENGTH, TURNED_LENGTH = 3, 4

local function partProblem(part: PartRecord): string?
	if Parts.Types[part.t] == nil then
		return `is of the unknown type {part.t}`
	elseif not Places.canBeSaved(part.at) then
		return `is at "{part.at}"`
	elseif Places.needsPosition(part.at) and part.p == nil then
		return "is on the ground without a position"
	elseif not RecordLists.isBetween(part.c, 0, 100) then
		return `has the condition {part.c}`
	elseif
		part.b ~= nil and (typeof(part.b) ~= "string" or not string.match(part.b, "^[0-8]*$"))
	then
		return `has the bolts {part.b}`
	elseif
		part.q ~= nil
		and not (RecordLists.isBetween(part.q, 0, BEST_QUALITY) and RecordLists.isWhole(part.q))
	then
		return `has the quality {part.q}`
	end
	if part.x then
		for key, value in part.x do
			if not PartValues.isValid(part.t, key, value) then
				return `has {key} = {value}`
			end
		end
	end
	if part.p then
		if #part.p ~= POSITION_LENGTH and #part.p ~= TURNED_LENGTH then
			return `has a position of {#part.p} numbers`
		end
		for _, number in part.p do
			if not RecordLists.isFinite(number) then
				return `has {number} in its position`
			end
		end
	end
	return nil
end

local function problemOf(parts: { PartRecord }): string?
	local seen: { [string]: boolean? } = {}
	for _, part in parts do
		if typeof(part.u) ~= "string" then
			return `a {part.t} has no id`
		elseif seen[part.u] then
			return `two parts have the id {part.u}`
		end
		seen[part.u] = true
		local problem = partProblem(part)
		if problem then
			return `part {part.u} {problem}`
		end
	end
	return nil
end

local function shortenPart(part: PartRecord)
	part.c = RecordLists.rounded(part.c)
	if part.q == NEW_QUALITY then
		part.q = nil
	end
	if part.p then
		for axis, distance in part.p do
			part.p[axis] = RecordLists.rounded(distance)
		end
	end
	if part.x then
		local values = PartValues.ByType[part.t] :: { [string]: PartValues.Value }
		local kept: { [string]: number } = {}
		for key, value in part.x do
			local short = RecordLists.rounded(value)
			if short ~= values[key].Default then
				kept[key] = short
			end
		end
		part.x = if next(kept) then kept else nil
	end
end

-- The nearest value a part may have under this key, or nil when none is near.
local function nearestOfPart(partType: string, key: string, value: number): number?
	local values = PartValues.ByType[partType]
	local rule = values and values[key]
	if rule == nil or not RecordLists.isFinite(value) then
		return nil
	end
	local nearest = math.clamp(value, rule.Min, rule.Max)
	return if PartValues.isValid(partType, key, nearest) then nearest else nil
end

local function mendPart(part: PartRecord, notes: { string })
	if part.x == nil then
		return
	end
	local kept = RecordLists.mendValues(`part {part.u} ({part.t})`, part.x, function(key, value)
		return nearestOfPart(part.t, key, value)
	end, notes)
	part.x = if next(kept) then kept else nil
end

local function partId(part: PartRecord): string
	return part.u
end

--[[
	What a farm's record holds of its parts (file 04, section 6). It belongs to
	the save system, because the parts, the carrying, the cars and the farm all
	work with it.
]]
local Module: SaveTypes.Drawer<{ PartRecord }> = {
	Record = "Farm",
	Name = "parts",
	IsAlwaysThere = true,
	Blank = function(): { PartRecord }
		return {}
	end,
	Problem = problemOf,
	-- Leaves out what a reader fills in: quality 1, and extra values that are
	-- as in a new part.
	Shorten = function(parts: { PartRecord }): { PartRecord }
		local dense = RecordLists.withoutHoles(parts)
		for _, part in dense do
			shortenPart(part)
		end
		return dense
	end,
	Mend = function(parts: { PartRecord }): ({ PartRecord }, { string })
		local notes: { string } = {}
		local kept = RecordLists.withoutCopies(parts, partId, notes)
		for _, part in kept do
			mendPart(part, notes)
		end
		return kept, notes
	end,
}

return Module
