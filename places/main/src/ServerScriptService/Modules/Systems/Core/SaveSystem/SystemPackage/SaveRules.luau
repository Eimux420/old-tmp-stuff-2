--!strict

const HttpService = game:GetService("HttpService")

const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const SaveTypes = require("./SaveTypes")

type Farm = SaveTypes.Farm
type PartRecord = Types.PartRecord
type Save = SaveTypes.Save
type VehicleRecord = Types.VehicleRecord

-- File 04, section 9.5: a save stays under 1 MB. A real one has 30 to 110 KB,
-- so one this big holds a mistake.
const MOST_CHARACTERS = 1_000_000
-- Numbers in a record are saved with two decimals (file 04, section 6). The
-- live record keeps all of them.
const ROUNDING = 100
const NEW_QUALITY = 1
const BEST_QUALITY = 2

-- The fields of each record (SaveTypes and Shared/Types). For one value it
-- can't store, Roblox refuses every write of the whole save. So a field
-- nobody knows is found here, where it gets a name.
const SAVE_FIELDS = { schema = true, cash = true, farms = true }
const FARMS_FIELDS = { main = true, hardcore = true }
const FARM_FIELDS = { parts = true, vehicles = true }
const PART_FIELDS =
	{ u = true, t = true, at = true, b = true, c = true, q = true, x = true, p = true }
const VEHICLE_FIELDS = { v = true, k = true, x = true }

-- What a part's "at" can say.
const PLACES = {
	"^car:[^:]+:[^:]+$",
	"^stand:[^:]+:[^:]+$",
	"^box:[^:]+$",
	"^bp:[^:]+$",
	"^lost$",
	"^world$",
}
const POSITION_LENGTH = 3

const VEHICLE_VALUES: { [string]: PartValues.VehicleValue? } = {}
for _, value in PartValues.Vehicle do
	VEHICLE_VALUES[value.Key] = value
end

--[[
	The rules every save follows (file 04, sections 6 and 9.5): what stops it
	from being saved, how it is made small, and what is put right when it loads.
]]
local Module = {}

-- NaN fails both comparisons.
local function isBetween(value: unknown, min: number, max: number): boolean
	return typeof(value) == "number" and value >= min and value <= max
end

local function isFinite(value: unknown): boolean
	return typeof(value) == "number" and math.abs(value) < math.huge
end

local function isWhole(value: number): boolean
	return value % 1 == 0
end

local function rounded(value: number): number
	return math.round(value * ROUNDING) / ROUNDING
end

local function isPlace(at: unknown): boolean
	if typeof(at) ~= "string" then
		return false
	end
	for _, pattern in PLACES do
		if string.match(at, pattern) then
			return true
		end
	end
	return false
end

local function unknownField(record: any, fields: { [string]: boolean }): string?
	for field in record do
		if not fields[field] then
			return `the unknown field {field}`
		end
	end
	return nil
end

local function isVehicleValue(rule: PartValues.VehicleValue, value: unknown): boolean
	return isBetween(value, rule.Min, rule.Max) and (not rule.IsWhole or isWhole(value :: number))
end

local function partProblem(part: PartRecord): string?
	local unknown = unknownField(part, PART_FIELDS)
	if unknown then
		return `has {unknown}`
	elseif Parts.Types[part.t] == nil then
		return `is of the unknown type {part.t}`
	elseif not isPlace(part.at) then
		return `is at "{part.at}"`
	elseif part.at == "world" and part.p == nil then
		return "is in the yard without a position"
	elseif not isBetween(part.c, 0, 100) then
		return `has the condition {part.c}`
	elseif
		part.b ~= nil and (typeof(part.b) ~= "string" or not string.match(part.b, "^[0-8]*$"))
	then
		return `has the bolts {part.b}`
	elseif part.q ~= nil and not (isBetween(part.q, 0, BEST_QUALITY) and isWhole(part.q)) then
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
		if #part.p ~= POSITION_LENGTH then
			return `has a position of {#part.p} numbers`
		end
		for _, distance in part.p do
			if not isFinite(distance) then
				return `is {distance} studs away`
			end
		end
	end
	return nil
end

local function vehicleProblem(vehicle: VehicleRecord): string?
	local unknown = unknownField(vehicle, VEHICLE_FIELDS)
	if unknown then
		return `has {unknown}`
	elseif typeof(vehicle.k) ~= "string" then
		return "is of no kind"
	end
	for key, value in vehicle.x do
		local rule = VEHICLE_VALUES[key]
		if rule == nil or (rule.IsSaved and not isVehicleValue(rule, value)) then
			return `has {key} = {value}`
		end
	end
	return nil
end

local function farmProblem(farm: Farm): string?
	local unknown = unknownField(farm, FARM_FIELDS)
	if unknown then
		return `it has {unknown}`
	end
	local seen: { [string]: boolean? } = {}
	for _, part in farm.parts do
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
	local seenVehicles: { [string]: boolean? } = {}
	for _, vehicle in farm.vehicles do
		if typeof(vehicle.v) ~= "string" then
			return `a {vehicle.k} has no id`
		elseif seenVehicles[vehicle.v] then
			return `two vehicles have the id {vehicle.v}`
		end
		seenVehicles[vehicle.v] = true
		local problem = vehicleProblem(vehicle)
		if problem then
			return `vehicle {vehicle.v} {problem}`
		end
	end
	return nil
end

local function farmsOf(save: Save): { [string]: Farm }
	return { main = save.farms.main, hardcore = save.farms.hardcore }
end

-- A list without holes. After list[3] = nil, JSON would drop every part from
-- the fourth on.
local function withoutHoles<T>(list: { T }): { T }
	local dense = {}
	for _, item in list do
		table.insert(dense, item)
	end
	return dense
end

local function shortenPart(part: PartRecord)
	part.c = rounded(part.c)
	if part.q == NEW_QUALITY then
		part.q = nil
	end
	if part.p then
		for axis, distance in part.p do
			part.p[axis] = rounded(distance)
		end
	end
	if part.x then
		local values = PartValues.ByType[part.t] :: { [string]: PartValues.Value }
		local kept: { [string]: number } = {}
		for key, value in part.x do
			local short = rounded(value)
			if short ~= values[key].Default then
				kept[key] = short
			end
		end
		part.x = if next(kept) then kept else nil
	end
end

local function shortenVehicle(vehicle: VehicleRecord)
	local kept: { [string]: number } = {}
	for key, value in vehicle.x do
		local rule = VEHICLE_VALUES[key]
		if rule and rule.IsSaved then
			kept[key] = rounded(value)
		end
	end
	vehicle.x = kept
end

-- The nearest value a part may have under this key, or nil when none is near.
local function nearestOfPart(partType: string, key: string, value: number): number?
	local values = PartValues.ByType[partType]
	local rule = values and values[key]
	if rule == nil or not isFinite(value) then
		return nil
	end
	local nearest = math.clamp(value, rule.Min, rule.Max)
	return if PartValues.isValid(partType, key, nearest) then nearest else nil
end

-- The same for a vehicle.
local function nearestOfVehicle(key: string, value: number): number?
	local rule = VEHICLE_VALUES[key]
	if rule == nil or not isFinite(value) then
		return nil
	end
	local nearest = math.clamp(value, rule.Min, rule.Max)
	return if isVehicleValue(rule, nearest) then nearest else nil
end

-- Moves extra values into their ranges. One that can't be moved goes, and its
-- owner has the value of a new one there.
local function mendValues(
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

local function mendPart(part: PartRecord, notes: { string })
	if part.x == nil then
		return
	end
	local kept = mendValues(`part {part.u} ({part.t})`, part.x, function(key, value)
		return nearestOfPart(part.t, key, value)
	end, notes)
	part.x = if next(kept) then kept else nil
end

local function mendVehicle(vehicle: VehicleRecord, notes: { string })
	local owner = `vehicle {vehicle.v} ({vehicle.k})`
	vehicle.x = mendValues(owner, vehicle.x, nearestOfVehicle, notes)
end

-- The first part or vehicle with each id. The others would be free copies.
local function withoutCopies<T>(list: { T }, idOf: (item: T) -> string, notes: { string }): { T }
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

local function partId(part: PartRecord): string
	return part.u
end

local function vehicleId(vehicle: VehicleRecord): string
	return vehicle.v
end

--[[
	Says what is wrong with a save, or nil when it may be stored. It stops at
	the first mistake.
]]
function Module.problem(save: Save): string?
	local schema = save.schema
	local unknown = unknownField(save, SAVE_FIELDS)
	if unknown then
		return `it has {unknown}`
	elseif typeof(schema) ~= "number" or not isWhole(schema) or schema < 1 then
		return `its schema is {schema}`
	elseif not isFinite(save.cash) or save.cash < 0 then
		return `its cash is {save.cash}`
	elseif typeof(save.farms) ~= "table" or typeof(save.farms.main) ~= "table" then
		return "it has no main farm"
	end
	local unknownFarm = unknownField(save.farms, FARMS_FIELDS)
	if unknownFarm then
		return `its farms have {unknownFarm}`
	end
	for name, farm in farmsOf(save) do
		local problem = farmProblem(farm)
		if problem then
			return `{name} farm: {problem}`
		end
	end
	return nil
end

--[[
	Makes the copy of a save that a store gets, or says why this save must not
	be stored. The copy leaves out what a reader fills in: quality 1, and extra
	values that are as in a new part.
]]
function Module.pack(save: Save): (Save?, string?)
	local problem = Module.problem(save)
	if problem then
		return nil, problem
	end
	local packed = deepCopy(save)
	for _, farm in farmsOf(packed) do
		farm.parts = withoutHoles(farm.parts)
		farm.vehicles = withoutHoles(farm.vehicles)
		for _, part in farm.parts do
			shortenPart(part)
		end
		for _, vehicle in farm.vehicles do
			shortenVehicle(vehicle)
		end
	end
	local characters = #HttpService:JSONEncode(packed)
	if characters > MOST_CHARACTERS then
		return nil, `it has {characters} characters, more than {MOST_CHARACTERS}`
	end
	return packed, nil
end

--[[
	Puts right what may be wrong in a save that was just loaded (file 04,
	section 6), and gives a line for the log about each thing it changed.
]]
function Module.mend(save: Save): { string }
	local notes: { string } = {}
	for _, farm in farmsOf(save) do
		farm.parts = withoutCopies(farm.parts, partId, notes)
		farm.vehicles = withoutCopies(farm.vehicles, vehicleId, notes)
		for _, part in farm.parts do
			mendPart(part, notes)
		end
		for _, vehicle in farm.vehicles do
			mendVehicle(vehicle, notes)
		end
	end
	return notes
end

return Module
