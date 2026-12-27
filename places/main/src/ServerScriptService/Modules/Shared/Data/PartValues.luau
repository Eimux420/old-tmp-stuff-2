--!strict

--[[
	The extra values a part record keeps beside its condition (file 01, section
	14.2), and the values each vehicle keeps. Keys are stored in saved farms, so
	they stay as they are once a farm has saved them.
]]

const Parts = require("./Parts")

export type Value = {
	Key: string,
	Meaning: string,
	Unit: string?,
	Min: number,
	Max: number,
	-- The step file 01 gives. isValid checks only the range, because the
	-- mixture's steps miss its own factory setting (docs/specs/setup.md,
	-- question 2).
	Step: number?,
	Options: { number }?, -- the only values allowed, when file 01 lists them
	IsWhole: boolean, -- switches and counts take whole numbers only
	Default: number, -- its value in a new part
}

export type VehicleValue = {
	Key: string,
	Meaning: string,
	Unit: string?,
	Min: number,
	Max: number,
	IsWhole: boolean,
	IsSaved: boolean,
}

type ValueSpec = {
	Key: string,
	Types: { string },
	Meaning: string,
	Unit: string?,
	Min: number,
	Max: number,
	Step: number?,
	Options: { number }?,
	IsWhole: boolean?,
	Default: number,
}

local Module = {}

-- crk belongs to every part type of a car, and pl to every type that plugs into
-- the loom.
const EVERY_TYPE: { string } = {}
const PLUGGED: { string } = {}
for _, partType in Parts.TypeList do
	table.insert(EVERY_TYPE, partType.Id)
	if partType.HasPlug then
		table.insert(PLUGGED, partType.Id)
	end
end

const CARBURETTORS = { "carb_single", "carb_twin", "carb_racing" }

-- A switch is 0 or 1.
local function switch(key: string, types: { string }, meaning: string, default: number?): ValueSpec
	return {
		Key = key,
		Types = types,
		Meaning = meaning,
		Min = 0,
		Max = 1,
		IsWhole = true,
		Default = default or 0,
	}
end

local function amount(
	key: string,
	types: { string },
	meaning: string,
	unit: string,
	min: number,
	max: number,
	default: number
): ValueSpec
	return {
		Key = key,
		Types = types,
		Meaning = meaning,
		Unit = unit,
		Min = min,
		Max = max,
		Default = default,
	}
end

const SPECS: { ValueSpec } = {
	switch("crk", EVERY_TYPE, "Cracked, split or frozen: cannot be rebuilt or repaired"),
	switch("pl", PLUGGED, "Plug connected"),
	switch("fp", { "block_1300" }, "Frost plug popped: leaks coolant"),
	amount("oil", { "oilpan" }, "Engine oil", "L", 0, 4.5, 0),
	switch("grade", { "oilpan" }, "Oil grade: 0 summer oil, 1 winter oil", 1),
	amount("dirt", { "oilpan" }, "Oil dirt", "%", 0, 100, 0),
	switch("milk", { "oilpan" }, "Coolant in the oil (blown head gasket or water damage)"),
	amount("cool", { "radiator" }, "Coolant", "L", 0, 5, 0),
	amount("af", { "radiator" }, "Antifreeze share of the coolant", "%", 0, 100, 50),
	amount("bf", { "master_cyl" }, "Brake fluid", "%", 0, 100, 0),
	amount("fuel", { "tank_40" }, "Petrol", "L", 0, 40, 0),
	switch("deice", { "tank_40" }, "Fuel line de-icer added"),
	amount("fuel", { "jerrycan" }, "Petrol", "L", 0, 10, 10),
	amount("chg", { "battery_std", "battery_hd" }, "Charge", "%", 0, 100, 80),
	{
		Key = "mix",
		Types = CARBURETTORS,
		Meaning = "Air to fuel ratio",
		Min = 11,
		Max = 17,
		Step = 0.2,
		Default = 14.5,
	},
	amount("air", CARBURETTORS, "Air filter element", "%", 0, 100, 100),
	{
		Key = "tim",
		Types = { "dist_stock", "ign_electronic" },
		Meaning = "Ignition timing",
		Unit = "degrees",
		Min = 4,
		Max = 20,
		Step = 1,
		Default = 10,
	},
	amount("belt", { "alternator" }, "Fan belt (0 means no belt)", "%", 0, 100, 100),
	amount("pads", { "corner_front", "corner_rally" }, "Brake pads", "%", 0, 100, 100),
	amount("shoe", { "brakes_rear" }, "Brake shoes", "%", 0, 100, 100),
	switch("al", { "rack" }, "Out of alignment: the car pulls"),
	{
		Key = "out",
		Types = { "headlights", "rearlights" },
		Meaning = "Bulbs out",
		Unit = "count",
		Min = 0,
		Max = 2,
		IsWhole = true,
		Default = 0,
	},
	amount("blade", { "wipers" }, "Wiper blades", "%", 0, 100, 100),
	amount("wash", { "wipers" }, "Washer fluid", "L", 0, 2, 0),
	amount("wmix", { "wipers" }, "Winter mix share of the washer fluid", "%", 0, 100, 0),
	{
		Key = "tyre",
		Types = { "wheel_steel" },
		Meaning = "Tyre: 0 summer, 1 winter, 2 studded, 3 race studs",
		Min = 0,
		Max = 3,
		IsWhole = true,
		Default = 1,
	},
	amount("tread", { "wheel_steel" }, "Tyre tread", "%", 0, 100, 100),
	{
		Key = "bar",
		Types = { "wheel_steel" },
		Meaning = "Tyre pressure",
		Unit = "bar",
		Min = 1.4,
		Max = 2.6,
		Step = 0.1,
		Default = 2,
	},
	-- Only means something on the rear wheels.
	switch("chain", { "wheel_steel" }, "Snow chains on"),
	amount("gox", { "gearbox_4" }, "Gear oil", "L", 0, 1.2, 1.2),
	amount("gox", { "axle_rear" }, "Gear oil", "L", 0, 1, 1),
	{
		Key = "fd",
		Types = { "axle_rear" },
		Meaning = "Final drive",
		Min = 3.7,
		Max = 4.88,
		Options = { 3.7, 3.89, 4.11, 4.44, 4.88 },
		Default = 4.11,
	},
	switch("lsd", { "axle_rear" }, "Limited-slip differential"),
	switch("qc", { "axle_rear" }, "Quick-change gears"),
}

-- The values each vehicle keeps, not each part.
const VEHICLE: { VehicleValue } = {
	{
		Key = "te",
		Meaning = "Engine temperature Te",
		Unit = "°C",
		Min = -40,
		Max = 130,
		IsWhole = false,
		IsSaved = true,
	},
	{
		-- From os.time(), which is the same on every server and goes on while
		-- the farm is not loaded.
		Key = "tet",
		Meaning = "When te was set",
		Unit = "s since 1970",
		Min = 0,
		Max = 4_102_444_800, -- the start of 2100
		IsWhole = true,
		IsSaved = true,
	},
	{
		Key = "cab",
		Meaning = "Cabin air",
		Unit = "°C",
		Min = -40,
		Max = 30,
		IsWhole = false,
		IsSaved = false,
	},
	{
		Key = "odo",
		Meaning = "Odometer",
		Unit = "km",
		Min = 0,
		Max = 99999,
		IsWhole = false,
		IsSaved = true,
	},
	{
		Key = "stk",
		Meaning = "Sticker days left; 0 means none",
		Unit = "in-game days",
		Min = 0,
		Max = 35,
		IsWhole = false,
		IsSaved = true,
	},
	{
		Key = "frost",
		Meaning = "Frost on the windscreen",
		Unit = "%",
		Min = 0,
		Max = 100,
		IsWhole = false,
		IsSaved = true,
	},
	{
		Key = "sunk",
		Meaning = "Waiting for Bengt",
		Min = 0,
		Max = 1,
		IsWhole = true,
		IsSaved = true,
	},
	{
		-- 1 from the first day until the wheels are on and the car is let down.
		Key = "blk",
		Meaning = "Stands on its blocks",
		Min = 0,
		Max = 1,
		IsWhole = true,
		IsSaved = true,
	},
	{
		-- Of the van. The Kettu's tank is a part, and keeps its own.
		Key = "fuel",
		Meaning = "Petrol",
		Unit = "L",
		Min = 0,
		Max = 50,
		IsWhole = false,
		IsSaved = true,
	},
}

const BY_TYPE: { [string]: { [string]: Value? }? } = {}
for _, spec in SPECS do
	local value: Value = {
		Key = spec.Key,
		Meaning = spec.Meaning,
		Unit = spec.Unit,
		Min = spec.Min,
		Max = spec.Max,
		Step = spec.Step,
		Options = spec.Options,
		IsWhole = spec.IsWhole == true,
		Default = spec.Default,
	}
	for _, typeId in spec.Types do
		local values = BY_TYPE[typeId]
		if values then
			values[spec.Key] = value
		else
			BY_TYPE[typeId] = { [spec.Key] = value }
		end
	end
end

-- Each part type's extra values, by key.
Module.ByType = BY_TYPE
Module.Vehicle = VEHICLE

--[[
	Says whether a value may stand in a saved part of this type under this key:
	a finite number inside its range, one of its allowed values where file 01
	lists them, and a whole number for switches and counts.
]]
function Module.isValid(typeId: string, key: string, value: unknown): boolean
	local values = BY_TYPE[typeId]
	local extra = if values then values[key] else nil
	if not extra or typeof(value) ~= "number" then
		return false
	end
	-- NaN fails every comparison, and infinity fails the range.
	if not (value >= extra.Min and value <= extra.Max) then
		return false
	end
	if extra.IsWhole and value % 1 ~= 0 then
		return false
	end
	local options = extra.Options
	return options == nil or table.find(options, value) ~= nil
end

return Module
