--!strict

const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

const RecordLists = require("./RecordLists")
const SaveTypes = require("../SystemPackage/SaveTypes")

type VehicleRecord = Types.VehicleRecord

const VALUES: { [string]: PartValues.VehicleValue? } = {}
for _, value in PartValues.Vehicle do
	VALUES[value.Key] = value
end

local function isVehicleValue(rule: PartValues.VehicleValue, value: unknown): boolean
	return RecordLists.isBetween(value, rule.Min, rule.Max)
		and (not rule.IsWhole or RecordLists.isWhole(value :: number))
end

local function vehicleProblem(vehicle: VehicleRecord): string?
	if typeof(vehicle.k) ~= "string" then
		return "is of no kind"
	end
	for key, value in vehicle.x do
		local rule = VALUES[key]
		if rule == nil or (rule.IsSaved and not isVehicleValue(rule, value)) then
			return `has {key} = {value}`
		end
	end
	return nil
end

local function problemOf(vehicles: { VehicleRecord }): string?
	local seen: { [string]: boolean? } = {}
	for _, vehicle in vehicles do
		if typeof(vehicle.v) ~= "string" then
			return `a {vehicle.k} has no id`
		elseif seen[vehicle.v] then
			return `two vehicles have the id {vehicle.v}`
		end
		seen[vehicle.v] = true
		local problem = vehicleProblem(vehicle)
		if problem then
			return `vehicle {vehicle.v} {problem}`
		end
	end
	return nil
end

local function shortenVehicle(vehicle: VehicleRecord)
	local kept: { [string]: number } = {}
	for key, value in vehicle.x do
		local rule = VALUES[key]
		if rule and rule.IsSaved then
			kept[key] = RecordLists.rounded(value)
		end
	end
	vehicle.x = kept
end

-- The nearest value a vehicle may have under this key, or nil when none is
-- near.
local function nearestOfVehicle(key: string, value: number): number?
	local rule = VALUES[key]
	if rule == nil or not RecordLists.isFinite(value) then
		return nil
	end
	local nearest = math.clamp(value, rule.Min, rule.Max)
	return if isVehicleValue(rule, nearest) then nearest else nil
end

local function mendVehicle(vehicle: VehicleRecord, notes: { string })
	local owner = `vehicle {vehicle.v} ({vehicle.k})`
	vehicle.x = RecordLists.mendValues(owner, vehicle.x, nearestOfVehicle, notes)
end

local function vehicleId(vehicle: VehicleRecord): string
	return vehicle.v
end

--[[
	What a farm's record holds of its vehicles (file 04, section 6). It belongs
	to the save system for the same reason as the parts do.
]]
local Module: SaveTypes.Drawer<{ VehicleRecord }> = {
	Record = "Farm",
	Name = "vehicles",
	IsAlwaysThere = true,
	Blank = function(): { VehicleRecord }
		return {}
	end,
	Problem = problemOf,
	Shorten = function(vehicles: { VehicleRecord }): { VehicleRecord }
		local dense = RecordLists.withoutHoles(vehicles)
		for _, vehicle in dense do
			shortenVehicle(vehicle)
		end
		return dense
	end,
	Mend = function(vehicles: { VehicleRecord }): ({ VehicleRecord }, { string })
		local notes: { string } = {}
		local kept = RecordLists.withoutCopies(vehicles, vehicleId, notes)
		for _, vehicle in kept do
			mendVehicle(vehicle, notes)
		end
		return kept, notes
	end,
}

return Module
