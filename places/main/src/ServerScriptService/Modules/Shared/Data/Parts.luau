--!strict

--[[
	The Kettu's part types and slots, copied from file 01: the 55 parts
	(section 3), what must be fitted first (section 4.2), the upgrades
	(section 11.1) and the part catalog (section 14.1). And the things that
	players carry and a farm saves like a part, though they fit on no car.

	Part type ids and slot ids are stored in saved farms, so they stay as they
	are once a farm has saved them. A new part gets a new id.
]]

export type Group =
	"Engine"
	| "Drivetrain"
	| "Fuel"
	| "Cooling"
	| "Electrics"
	| "Brakes"
	| "Suspension"
	| "Body"
	| "Interior"
	| "Wheels"
-- The rebuild kits of file 01, section 9.3.
export type Kit = "Engine" | "Drivetrain" | "Suspension" | "Brake" | "Electrical" | "General"
-- Where crashes reach a part (file 01, section 9.1). Side means the slot's own
-- side.
export type Zone = "Front" | "Rear" | "Side" | "Under" | "Roof" | "Cabin"
-- Free parts: one fixed copy per farm, or random ones in bins and crates.
export type Find = "FactoryFixed" | "FactoryBins" | "NorthpointFixed" | "NorthpointCrates"
-- The race class an upgrade needs (file 01, section 11.3).
export type Class = "Stock" | "Modified" | "Open" | "Any"

export type Bolts = {
	Count: number,
	Size: number, -- mm, for show only: every tool fits every bolt
}

export type PartType = {
	Id: string,
	Name: string,
	Slots: { string },
	Bolts: { Bolts },
	Mass: number, -- kg
	Price: number?, -- new, in dalers; nil when nobody sells it
	-- Oskari orders it: paid at once, delivered the next in-game morning.
	CanOrder: boolean,
	Sellers: { string },
	Kit: Kit?, -- nil when it cannot be rebuilt
	-- Multiplies the condition a crash takes; 0 means crashes never harm it.
	Fragility: number,
	-- Lower and upper km/h of speed change; nil when it stays in place.
	BreaksOff: { number }?,
	HasPlug: boolean, -- plugs into the wiring loom
	IsNewOnly: boolean, -- Bengt never sells it used
	Finds: { Find },
	IsUpgrade: boolean,
	Class: Class?, -- upgrades only
	PassesRoadCheck: boolean?, -- upgrades only
	PlugCount: number?, -- the wiring loom: how many plugs it takes
	-- Fitted by holding instead of bolting: the windscreen seal, the grille
	-- cover clips.
	HoldSeconds: number?,
	IsBigGlass: boolean?, -- carried by two players
}

export type BarnState = "Good" | "Broken" | "Missing"
export type BarnPlace = "Fitted" | "Stand" | "Box" | "Wall"

export type Barn = {
	State: BarnState,
	Place: BarnPlace?, -- nil when missing
	Note: string?, -- what is wrong with it, or what else to know
}

export type Slot = {
	Id: string,
	-- Its row in file 01's table of 55 parts; nil for the slots upgrades bring.
	Number: number?,
	Group: Group,
	-- The install level: rebuilding a car fits level 1 first.
	Level: number,
	Zones: { Zone },
	FitFirst: { string }, -- slots that must be filled first
	-- Part of the engine, so it may be fitted on the engine stand too.
	IsOnEngine: boolean,
	IsStandOnly: boolean, -- fits only while the engine is on the stand
	NeedsEngineInCar: boolean, -- needs the engine lifted into the car first
	Factory: string?, -- the part type the factory fitted
	Barn: Barn?, -- that part when the barn first opens
}

type PartSpec = {
	Id: string,
	Name: string,
	Slots: { string },
	Bolts: { Bolts },
	Mass: number,
	Price: number?,
	CanOrder: boolean?,
	Sellers: { string }?,
	Kit: Kit?,
	Fragility: number,
	BreaksOff: { number }?,
	HasPlug: boolean?,
	IsNewOnly: boolean?,
	Finds: { Find }?,
	Class: Class?,
	PassesRoadCheck: boolean?,
	PlugCount: number?,
	HoldSeconds: number?,
	IsBigGlass: boolean?,
}

type SlotSpec = {
	Id: string,
	Number: number?,
	Group: Group,
	Level: number,
	Zones: { Zone },
	FitFirst: { string }?,
	IsOnEngine: boolean?,
	IsStandOnly: boolean?,
	NeedsEngineInCar: boolean?,
	Factory: string?,
	Barn: Barn?,
}

-- bolts(3, 14, 1, 12) is 3 bolts of 14 mm and 1 of 12 mm.
local function bolts(...: number): { Bolts }
	local list = {}
	local values = { ... }
	for index = 1, #values, 2 do
		table.insert(list, { Count = values[index], Size = values[index + 1] })
	end
	return list
end

-- Typed one by one, so each find is checked against the Find type.
local function found(...: Find): { Find }
	return { ... }
end

local function partType(spec: PartSpec): PartType
	return {
		Id = spec.Id,
		Name = spec.Name,
		Slots = spec.Slots,
		Bolts = spec.Bolts,
		Mass = spec.Mass,
		Price = spec.Price,
		CanOrder = spec.CanOrder == true,
		Sellers = spec.Sellers or { "Oskari" },
		Kit = spec.Kit,
		Fragility = spec.Fragility,
		BreaksOff = spec.BreaksOff,
		HasPlug = spec.HasPlug == true,
		IsNewOnly = spec.IsNewOnly == true,
		Finds = spec.Finds or {},
		IsUpgrade = false,
		Class = spec.Class,
		PassesRoadCheck = spec.PassesRoadCheck,
		PlugCount = spec.PlugCount,
		HoldSeconds = spec.HoldSeconds,
		IsBigGlass = spec.IsBigGlass,
	}
end

local function upgrade(part: PartType): PartType
	part.IsUpgrade = true
	return part
end

local function slot(spec: SlotSpec): Slot
	return {
		Id = spec.Id,
		Number = spec.Number,
		Group = spec.Group,
		Level = spec.Level,
		Zones = spec.Zones,
		FitFirst = spec.FitFirst or {},
		IsOnEngine = spec.IsOnEngine == true,
		IsStandOnly = spec.IsStandOnly == true,
		NeedsEngineInCar = spec.NeedsEngineInCar == true,
		Factory = spec.Factory,
		Barn = spec.Barn,
	}
end

local function good(place: BarnPlace, note: string?): Barn
	return { State = "Good", Place = place, Note = note }
end

local function broken(place: BarnPlace, note: string): Barn
	return { State = "Broken", Place = place, Note = note }
end

const MISSING: Barn = { State = "Missing" }

-- The part types of the Kettu's own 55 parts (file 01, sections 3 and 14.1).
-- Oskari sells each one new, and orders those marked CanOrder.
const KETTU_TYPES: { PartSpec } = {
	{
		Id = "block_1300",
		Name = "Engine block with crankshaft",
		Slots = { "block" },
		Bolts = bolts(3, 14),
		Mass = 55,
		Price = 900,
		CanOrder = true,
		Kit = "Engine",
		Fragility = 0.25,
	},
	{
		Id = "pistons_1300",
		Name = "Pistons and rods (set of 4)",
		Slots = { "pistons" },
		Bolts = bolts(8, 10),
		Mass = 4,
		Price = 420,
		CanOrder = true,
		Kit = "Engine",
		Fragility = 0,
	},
	{
		Id = "cam_stock",
		Name = "Camshaft and timing chain, with cover",
		Slots = { "cam" },
		Bolts = bolts(3, 8, 1, 12),
		Mass = 4,
		Price = 220,
		CanOrder = true,
		Kit = "Engine",
		Fragility = 0,
	},
	{
		Id = "oilpump",
		Name = "Oil pump",
		Slots = { "oilpump" },
		Bolts = bolts(3, 10),
		Mass = 2,
		Price = 140,
		Kit = "Engine",
		Fragility = 0,
		Finds = found("FactoryBins"),
	},
	{
		Id = "oilpan",
		Name = "Oil pan with drain plug",
		Slots = { "oilpan" },
		Bolts = bolts(6, 10, 1, 17),
		Mass = 3,
		Price = 90,
		Kit = "General",
		Fragility = 1,
		Finds = found("FactoryBins"),
	},
	{
		Id = "headgasket",
		Name = "Head gasket",
		Slots = { "gasket" },
		Bolts = {},
		Mass = 0.3,
		Price = 45,
		Fragility = 0,
		IsNewOnly = true,
	},
	{
		Id = "head_1300",
		Name = "Cylinder head, with valves and rocker shaft",
		Slots = { "head" },
		Bolts = bolts(8, 14),
		Mass = 16,
		Price = 480,
		CanOrder = true,
		Kit = "Engine",
		Fragility = 0.25,
	},
	{
		Id = "valvecover",
		Name = "Valve cover",
		Slots = { "valvecover" },
		Bolts = bolts(4, 8),
		Mass = 1.5,
		Price = 60,
		Kit = "General",
		Fragility = 0.5,
		Finds = found("FactoryBins"),
	},
	{
		Id = "carb_single",
		Name = "Carburettor, with intake manifold and air filter",
		Slots = { "carb" },
		Bolts = bolts(4, 12),
		Mass = 4,
		Price = 260,
		CanOrder = true,
		Kit = "Engine",
		Fragility = 0.5,
		Finds = found("NorthpointCrates"),
	},
	{
		Id = "exmani_stock",
		Name = "Exhaust manifold",
		Slots = { "exmani" },
		Bolts = bolts(4, 12),
		Mass = 7,
		Price = 150,
		Kit = "General",
		Fragility = 0.5,
	},
	{
		Id = "exhaust_stock",
		Name = "Exhaust pipe and silencer",
		Slots = { "exhaust" },
		Bolts = bolts(4, 12),
		Mass = 12,
		Price = 190,
		Kit = "General",
		Fragility = 1.5,
		BreaksOff = { 15, 50 },
	},
	{
		Id = "dist_stock",
		Name = "Distributor and coil",
		Slots = { "dist" },
		Bolts = bolts(1, 10, 2, 8),
		Mass = 2,
		Price = 160,
		Kit = "Electrical",
		Fragility = 0.5,
		HasPlug = true,
		Finds = found("FactoryFixed"),
	},
	{
		Id = "plugs",
		Name = "Spark plugs (set of 4)",
		Slots = { "plugs" },
		Bolts = bolts(4, 21),
		Mass = 0.2,
		Price = 40,
		Sellers = { "Oskari", "Mirja" },
		Fragility = 0,
		IsNewOnly = true,
	},
	{
		Id = "clutch_stock",
		Name = "Clutch and flywheel",
		Slots = { "clutch" },
		Bolts = bolts(6, 10),
		Mass = 12,
		Price = 260,
		CanOrder = true,
		Kit = "Drivetrain",
		Fragility = 0,
	},
	{
		Id = "gearbox_4",
		Name = "Gearbox, with gear lever",
		Slots = { "gearbox" },
		Bolts = bolts(6, 14),
		Mass = 28,
		Price = 520,
		CanOrder = true,
		Kit = "Drivetrain",
		Fragility = 0.5,
		Finds = found("FactoryFixed"),
	},
	{
		Id = "driveshaft",
		Name = "Driveshaft",
		Slots = { "driveshaft" },
		Bolts = bolts(4, 12),
		Mass = 9,
		Price = 210,
		CanOrder = true,
		Kit = "Drivetrain",
		Fragility = 0.5,
	},
	{
		Id = "axle_rear",
		Name = "Rear axle, with differential and leaf springs",
		Slots = { "axle" },
		Bolts = bolts(4, 17),
		Mass = 55,
		Price = 700,
		CanOrder = true,
		Kit = "Drivetrain",
		Fragility = 0.25,
	},
	{
		Id = "fuelpump",
		Name = "Fuel pump (mechanical)",
		Slots = { "fuelpump" },
		Bolts = bolts(2, 10),
		Mass = 1,
		Price = 110,
		Kit = "General",
		Fragility = 0.5,
		Finds = found("FactoryBins"),
	},
	{
		Id = "fuellines",
		Name = "Fuel lines",
		Slots = { "fuellines" },
		Bolts = bolts(4, 8),
		Mass = 1,
		Price = 70,
		Fragility = 0.5,
	},
	{
		Id = "tank_40",
		Name = "Fuel tank",
		Slots = { "tank" },
		Bolts = bolts(4, 12),
		Mass = 9,
		Price = 190,
		CanOrder = true,
		Kit = "General",
		Fragility = 1,
	},
	{
		Id = "waterpump",
		Name = "Water pump",
		Slots = { "waterpump" },
		Bolts = bolts(4, 10),
		Mass = 3,
		Price = 150,
		Kit = "General",
		Fragility = 0.5,
		Finds = found("FactoryBins"),
	},
	{
		Id = "thermostat",
		Name = "Thermostat",
		Slots = { "thermostat" },
		Bolts = bolts(2, 10),
		Mass = 0.3,
		Price = 35,
		Kit = "General",
		Fragility = 0,
		Finds = found("FactoryBins"),
	},
	{
		Id = "radiator",
		Name = "Radiator and hoses",
		Slots = { "radiator" },
		Bolts = bolts(2, 10, 4, 8),
		Mass = 7,
		Price = 240,
		CanOrder = true,
		Kit = "General",
		Fragility = 2,
	},
	{
		Id = "heater",
		Name = "Heater (core and fan)",
		Slots = { "heater" },
		Bolts = bolts(4, 8),
		Mass = 4,
		Price = 180,
		CanOrder = true,
		Kit = "Electrical",
		Fragility = 0,
		HasPlug = true,
	},
	{
		Id = "battery_std",
		Name = "Battery",
		Slots = { "battery" },
		Bolts = bolts(3, 10),
		Mass = 14,
		Price = 120,
		Sellers = { "Oskari", "Mirja" },
		Fragility = 1,
	},
	{
		Id = "loom",
		Name = "Wiring loom",
		Slots = { "loom" },
		Bolts = {},
		Mass = 6,
		Price = 300,
		CanOrder = true,
		Kit = "Electrical",
		Fragility = 0,
		PlugCount = 9,
	},
	{
		Id = "starter",
		Name = "Starter motor",
		Slots = { "starter" },
		Bolts = bolts(2, 14),
		Mass = 4.5,
		Price = 190,
		Kit = "Electrical",
		Fragility = 0.5,
		HasPlug = true,
		Finds = found("NorthpointCrates"),
	},
	{
		Id = "alternator",
		Name = "Alternator and fan belt",
		Slots = { "alternator" },
		Bolts = bolts(2, 12),
		Mass = 6,
		Price = 220,
		Kit = "Electrical",
		Fragility = 1,
		HasPlug = true,
		Finds = found("NorthpointFixed"),
	},
	{
		Id = "headlights",
		Name = "Headlights (pair)",
		Slots = { "headlights" },
		Bolts = bolts(4, 8),
		Mass = 3,
		Price = 140,
		Kit = "Electrical",
		Fragility = 2,
		BreaksOff = { 15, 40 },
		HasPlug = true,
		Finds = found("FactoryBins"),
	},
	{
		Id = "rearlights",
		Name = "Rear lights (pair, with brake lights and indicators)",
		Slots = { "rearlights" },
		Bolts = bolts(4, 8),
		Mass = 1.5,
		Price = 90,
		Kit = "Electrical",
		Fragility = 2,
		BreaksOff = { 15, 40 },
		HasPlug = true,
		Finds = found("FactoryBins"),
	},
	{
		Id = "wipers",
		Name = "Wipers and washer",
		Slots = { "wipers" },
		Bolts = bolts(2, 10),
		Mass = 2,
		Price = 120,
		Kit = "Electrical",
		Fragility = 1,
		BreaksOff = { 15, 40 },
		HasPlug = true,
		Finds = found("FactoryBins"),
	},
	{
		Id = "master_cyl",
		Name = "Brake master cylinder",
		Slots = { "master" },
		Bolts = bolts(2, 12),
		Mass = 2,
		Price = 170,
		CanOrder = true,
		Kit = "Brake",
		Fragility = 0.5,
	},
	{
		Id = "brakelines",
		Name = "Brake lines",
		Slots = { "brakelines" },
		Bolts = bolts(6, 10),
		Mass = 1,
		Price = 110,
		Fragility = 0.5,
		IsNewOnly = true,
	},
	{
		Id = "brakes_rear",
		Name = "Rear brakes (pair of drums)",
		Slots = { "brakes_r" },
		Bolts = bolts(4, 12),
		Mass = 14,
		Price = 180,
		CanOrder = true,
		Kit = "Brake",
		Fragility = 0.5,
	},
	{
		Id = "handbrake",
		Name = "Handbrake",
		Slots = { "handbrake" },
		Bolts = bolts(3, 10),
		Mass = 3,
		Price = 80,
		Kit = "Brake",
		Fragility = 0,
		Finds = found("FactoryBins"),
	},
	{
		Id = "corner_front",
		Name = "Front corner (strut, hub, disc brake)",
		Slots = { "corner_fl", "corner_fr" },
		Bolts = bolts(3, 12, 2, 14),
		Mass = 18,
		Price = 280,
		CanOrder = true,
		Kit = "Suspension",
		Fragility = 1,
	},
	{
		Id = "shocks_rear",
		Name = "Rear shock absorbers (pair)",
		Slots = { "shocks_r" },
		Bolts = bolts(4, 12),
		Mass = 4,
		Price = 160,
		Kit = "Suspension",
		Fragility = 0.5,
		Finds = found("NorthpointCrates"),
	},
	{
		Id = "rack",
		Name = "Steering rack, with column and track rods",
		Slots = { "rack" },
		Bolts = bolts(2, 14, 2, 17),
		Mass = 10,
		Price = 340,
		CanOrder = true,
		Kit = "Suspension",
		Fragility = 1,
	},
	{
		Id = "wheel_steer",
		Name = "Steering wheel",
		Slots = { "wheel_steer" },
		Bolts = bolts(1, 19),
		Mass = 2,
		Price = 70,
		Kit = "General",
		Fragility = 0,
		Finds = found("FactoryFixed"),
	},
	{
		Id = "bonnet_steel",
		Name = "Bonnet",
		Slots = { "bonnet" },
		Bolts = bolts(4, 10),
		Mass = 14,
		Price = 180,
		CanOrder = true,
		Kit = "General",
		Fragility = 1.5,
		BreaksOff = { 15, 60 },
	},
	{
		Id = "door",
		Name = "Door",
		Slots = { "door_l", "door_r" },
		Bolts = bolts(4, 12),
		Mass = 22,
		Price = 240,
		CanOrder = true,
		Kit = "General",
		Fragility = 1,
		BreaksOff = { 15, 60 },
	},
	{
		Id = "bumper_front",
		Name = "Front bumper and grille",
		Slots = { "bumper_f" },
		Bolts = bolts(3, 12),
		Mass = 8,
		Price = 150,
		Kit = "General",
		Fragility = 1.5,
		BreaksOff = { 15, 55 },
		Finds = found("FactoryBins"),
	},
	{
		Id = "bumper_rear",
		Name = "Rear bumper",
		Slots = { "bumper_r" },
		Bolts = bolts(2, 12),
		Mass = 6,
		Price = 110,
		Kit = "General",
		Fragility = 1.5,
		BreaksOff = { 15, 55 },
		Finds = found("FactoryBins"),
	},
	{
		Id = "windscreen",
		Name = "Windscreen",
		Slots = { "windscreen" },
		Bolts = {},
		Mass = 14,
		Price = 200,
		CanOrder = true,
		Fragility = 2,
		HoldSeconds = 4,
		IsBigGlass = true,
	},
	{
		Id = "seat_front",
		Name = "Front seat, with belt",
		Slots = { "seat_d", "seat_p" },
		Bolts = bolts(4, 12),
		Mass = 12,
		Price = 160,
		CanOrder = true,
		Kit = "General",
		Fragility = 0,
		Finds = found("FactoryBins"),
	},
	{
		Id = "seat_rear",
		Name = "Rear seat",
		Slots = { "seat_r" },
		Bolts = bolts(2, 10),
		Mass = 15,
		Price = 120,
		CanOrder = true,
		Kit = "General",
		Fragility = 0,
		Finds = found("FactoryBins"),
	},
	{
		Id = "dash",
		Name = "Dashboard (gauges, switches, ignition, choke knob)",
		Slots = { "dash" },
		Bolts = bolts(2, 10),
		Mass = 9,
		Price = 250,
		CanOrder = true,
		Kit = "Electrical",
		Fragility = 0,
		HasPlug = true,
	},
	{
		Id = "radio",
		Name = "Cassette radio",
		Slots = { "radio" },
		Bolts = bolts(2, 8),
		Mass = 1.5,
		Price = 90,
		Kit = "Electrical",
		Fragility = 0,
		HasPlug = true,
		Finds = found("NorthpointFixed"),
	},
	{
		Id = "wheel_steel",
		Name = "Wheel (steel rim and tyre)",
		Slots = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" },
		Bolts = bolts(4, 19),
		Mass = 11,
		Price = 140,
		Kit = "General",
		Fragility = 1,
		BreaksOff = { 15, 70 },
		-- File 01's find for wheels, "Northpoint crates (studded tyres)", is
		-- the shop item tyre_studded, not this part type.
	},
}

-- The 21 upgrades (file 01, sections 11.1 and 14.1). Greta sells the racing
-- parts, and Oskari and Mirja the ones marked for them. Halvor's racing
-- carburettor is a gift, never sold.
const UPGRADE_TYPES: { PartSpec } = {
	{
		Id = "carb_twin",
		Name = "Twin carburettors",
		Slots = { "carb" },
		Bolts = bolts(6, 12),
		Mass = 6,
		Price = 650,
		Sellers = { "Greta" },
		Kit = "Engine",
		Fragility = 0.5,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "carb_racing",
		Name = "Halvor's racing carburettor",
		Slots = { "carb" },
		Bolts = bolts(4, 12),
		Mass = 5,
		Sellers = {},
		Kit = "Engine",
		Fragility = 0.5,
		Class = "Open",
		PassesRoadCheck = false,
	},
	{
		Id = "cam_sport",
		Name = "Sport camshaft",
		Slots = { "cam" },
		Bolts = bolts(3, 8, 1, 12),
		Mass = 4,
		Price = 700,
		Sellers = { "Greta" },
		Kit = "Engine",
		Fragility = 0,
		Finds = found("NorthpointCrates"),
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "header",
		Name = "Exhaust header",
		Slots = { "exmani" },
		Bolts = bolts(4, 12),
		Mass = 6,
		Price = 500,
		Sellers = { "Greta" },
		Kit = "General",
		Fragility = 0.5,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "exhaust_straight",
		Name = "Straight-through exhaust",
		Slots = { "exhaust" },
		Bolts = bolts(4, 12),
		Mass = 8,
		Price = 200,
		Sellers = { "Greta" },
		Kit = "General",
		Fragility = 1.5,
		BreaksOff = { 15, 50 },
		Class = "Open",
		PassesRoadCheck = false,
	},
	{
		Id = "clutch_light",
		Name = "Light flywheel",
		Slots = { "clutch" },
		Bolts = bolts(6, 10),
		Mass = 8,
		Price = 300,
		Sellers = { "Greta" },
		Kit = "Drivetrain",
		Fragility = 0,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "ign_electronic",
		Name = "Electronic ignition",
		Slots = { "dist" },
		Bolts = bolts(1, 10, 2, 8),
		Mass = 2,
		Price = 280,
		Kit = "Electrical",
		Fragility = 0.5,
		HasPlug = true,
		Class = "Stock",
		PassesRoadCheck = true,
	},
	{
		Id = "corner_rally",
		Name = "Rally front corner",
		Slots = { "corner_fl", "corner_fr" },
		Bolts = bolts(3, 12, 2, 14),
		Mass = 18,
		Price = 500,
		Sellers = { "Greta" },
		Kit = "Suspension",
		Fragility = 1,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "shocks_rally",
		Name = "Rally rear shocks",
		Slots = { "shocks_r" },
		Bolts = bolts(4, 12),
		Mass = 4,
		Price = 400,
		Sellers = { "Greta" },
		Kit = "Suspension",
		Fragility = 0.5,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "arb_front",
		Name = "Front anti-roll bar",
		Slots = { "arb" },
		Bolts = bolts(4, 12),
		Mass = 6,
		Price = 180,
		Sellers = { "Greta" },
		Kit = "Suspension",
		Fragility = 0.5,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "lightbar",
		Name = "Light bar",
		Slots = { "lightbar" },
		Bolts = bolts(4, 10),
		Mass = 5,
		Price = 260,
		Sellers = { "Greta" },
		Kit = "Electrical",
		Fragility = 2,
		BreaksOff = { 15, 40 },
		HasPlug = true,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "rollcage",
		Name = "Roll cage",
		Slots = { "seat_r" },
		Bolts = bolts(12, 14),
		Mass = 40,
		Price = 900,
		Sellers = { "Greta" },
		Fragility = 0,
		-- File 01 has it "Needed in Open": it is allowed in any class, and the
		-- race system makes Open cars carry it.
		Class = "Any",
		PassesRoadCheck = true,
	},
	{
		Id = "seat_race",
		Name = "Racing seat",
		Slots = { "seat_d" },
		Bolts = bolts(4, 12),
		Mass = 4,
		Price = 450,
		Sellers = { "Greta" },
		Kit = "General",
		Fragility = 0,
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "harness",
		Name = "Harness",
		Slots = { "harness_d", "harness_p" },
		Bolts = bolts(4, 12),
		Mass = 2,
		Price = 200,
		Sellers = { "Greta" },
		Fragility = 0,
		Class = "Any",
		PassesRoadCheck = true,
	},
	{
		Id = "extinguisher",
		Name = "Fire extinguisher",
		Slots = { "extinguisher" },
		Bolts = bolts(2, 10),
		Mass = 2,
		Price = 40,
		Sellers = { "Greta" },
		Fragility = 0,
		Class = "Any",
		PassesRoadCheck = true,
	},
	{
		Id = "bonnet_glass",
		Name = "Fibreglass bonnet",
		Slots = { "bonnet" },
		Bolts = bolts(4, 10),
		Mass = 4,
		Price = 380,
		Sellers = { "Greta" },
		Kit = "General",
		Fragility = 2,
		BreaksOff = { 15, 50 },
		Class = "Modified",
		PassesRoadCheck = true,
	},
	{
		Id = "battery_hd",
		Name = "Heavy-duty battery",
		Slots = { "battery" },
		Bolts = bolts(3, 10),
		Mass = 18,
		Price = 220,
		Fragility = 1,
		Class = "Stock",
		PassesRoadCheck = true,
	},
	{
		Id = "blockheater",
		Name = "Block heater",
		Slots = { "blockheater" },
		Bolts = bolts(2, 12),
		Mass = 1,
		Price = 150,
		Kit = "Electrical",
		Fragility = 0,
		Class = "Stock",
		PassesRoadCheck = true,
	},
	{
		Id = "grille_cover",
		Name = "Grille cover",
		Slots = { "grille" },
		Bolts = {},
		Mass = 0.5,
		Price = 10,
		Sellers = { "Mirja" },
		Fragility = 1,
		BreaksOff = { 15, 30 },
		HoldSeconds = 1,
		Class = "Stock",
		PassesRoadCheck = true,
	},
	{
		Id = "skidplate",
		Name = "Skid plate",
		Slots = { "skidplate" },
		Bolts = bolts(4, 12),
		Mass = 10,
		Price = 160,
		Kit = "General",
		Fragility = 0.25,
		Class = "Stock",
		PassesRoadCheck = true,
	},
	{
		Id = "gauges",
		Name = "Rally gauges",
		Slots = { "gauges" },
		Bolts = bolts(2, 8),
		Mass = 1,
		Price = 120,
		Sellers = { "Greta" },
		Kit = "Electrical",
		Fragility = 0,
		HasPlug = true,
		Class = "Stock",
		PassesRoadCheck = true,
	},
}

const THING_TYPES: { PartSpec } = {
	{
		Id = "jerrycan",
		Name = "Jerrycan with petrol",
		Slots = {},
		Bolts = {},
		Mass = 9.5, -- with its 10 litres
		Price = 30,
		Sellers = { "Mirja" },
		Fragility = 0,
	},
}

-- The Kettu's 55 slots in file 01's order, then the 9 that upgrades bring.
-- One line each: id, row, group, install level, crash zones, fit first, then
-- the factory part and its state when the barn opens.
-- stylua: ignore start
const SLOT_LIST: { SlotSpec } = {
	{ Id = "block", Number = 1, Group = "Engine", Level = 1, Zones = { "Front" }, IsOnEngine = true, Factory = "block_1300", Barn = good("Stand") },
	{ Id = "pistons", Number = 2, Group = "Engine", Level = 2, Zones = { "Front" }, FitFirst = { "block" }, IsOnEngine = true, IsStandOnly = true, Factory = "pistons_1300", Barn = broken("Box", "one cracked") },
	{ Id = "cam", Number = 3, Group = "Engine", Level = 2, Zones = { "Front" }, FitFirst = { "block" }, IsOnEngine = true, Factory = "cam_stock", Barn = good("Box") },
	{ Id = "oilpump", Number = 4, Group = "Engine", Level = 3, Zones = { "Front" }, FitFirst = { "pistons" }, IsOnEngine = true, IsStandOnly = true, Factory = "oilpump", Barn = MISSING },
	{ Id = "oilpan", Number = 5, Group = "Engine", Level = 4, Zones = { "Under" }, FitFirst = { "oilpump" }, IsOnEngine = true, Factory = "oilpan", Barn = good("Box") },
	{ Id = "gasket", Number = 6, Group = "Engine", Level = 3, Zones = { "Front" }, FitFirst = { "pistons", "cam" }, IsOnEngine = true, Factory = "headgasket", Barn = broken("Box", "blown") },
	{ Id = "head", Number = 7, Group = "Engine", Level = 4, Zones = { "Front" }, FitFirst = { "gasket" }, IsOnEngine = true, Factory = "head_1300", Barn = good("Box") },
	{ Id = "valvecover", Number = 8, Group = "Engine", Level = 5, Zones = { "Front" }, FitFirst = { "head" }, IsOnEngine = true, Factory = "valvecover", Barn = good("Box") },
	{ Id = "carb", Number = 9, Group = "Engine", Level = 5, Zones = { "Front" }, FitFirst = { "head" }, IsOnEngine = true, Factory = "carb_single", Barn = MISSING },
	{ Id = "exmani", Number = 10, Group = "Engine", Level = 5, Zones = { "Front" }, FitFirst = { "head" }, IsOnEngine = true, Factory = "exmani_stock", Barn = MISSING },
	{ Id = "exhaust", Number = 11, Group = "Engine", Level = 6, Zones = { "Under", "Rear" }, FitFirst = { "exmani" }, NeedsEngineInCar = true, Factory = "exhaust_stock", Barn = broken("Box", "rusted through") },
	{ Id = "dist", Number = 12, Group = "Engine", Level = 3, Zones = { "Front" }, FitFirst = { "cam" }, IsOnEngine = true, Factory = "dist_stock", Barn = MISSING },
	{ Id = "plugs", Number = 13, Group = "Engine", Level = 5, Zones = { "Front" }, FitFirst = { "head" }, IsOnEngine = true, Factory = "plugs", Barn = broken("Box", "worn out") },
	{ Id = "clutch", Number = 14, Group = "Drivetrain", Level = 2, Zones = { "Front" }, FitFirst = { "block" }, IsOnEngine = true, Factory = "clutch_stock", Barn = broken("Box", "disc worn to the rivets") },
	{ Id = "gearbox", Number = 15, Group = "Drivetrain", Level = 3, Zones = { "Under" }, FitFirst = { "clutch" }, NeedsEngineInCar = true, Factory = "gearbox_4", Barn = MISSING },
	{ Id = "driveshaft", Number = 16, Group = "Drivetrain", Level = 4, Zones = { "Under" }, FitFirst = { "gearbox", "axle" }, Factory = "driveshaft", Barn = MISSING },
	{ Id = "axle", Number = 17, Group = "Drivetrain", Level = 1, Zones = { "Rear" }, Factory = "axle_rear", Barn = good("Fitted") },
	{ Id = "fuelpump", Number = 18, Group = "Fuel", Level = 3, Zones = { "Front" }, FitFirst = { "cam" }, IsOnEngine = true, Factory = "fuelpump", Barn = MISSING },
	{ Id = "fuellines", Number = 19, Group = "Fuel", Level = 2, Zones = { "Under" }, FitFirst = { "tank" }, Factory = "fuellines", Barn = broken("Fitted", "cracked") },
	{ Id = "tank", Number = 20, Group = "Fuel", Level = 1, Zones = { "Rear", "Under" }, Factory = "tank_40", Barn = MISSING },
	{ Id = "waterpump", Number = 21, Group = "Cooling", Level = 2, Zones = { "Front" }, FitFirst = { "block" }, IsOnEngine = true, Factory = "waterpump", Barn = MISSING },
	{ Id = "thermostat", Number = 22, Group = "Cooling", Level = 5, Zones = { "Front" }, FitFirst = { "head" }, IsOnEngine = true, Factory = "thermostat", Barn = MISSING },
	{ Id = "radiator", Number = 23, Group = "Cooling", Level = 6, Zones = { "Front" }, FitFirst = { "waterpump", "thermostat" }, NeedsEngineInCar = true, Factory = "radiator", Barn = broken("Box", "split by frozen water") },
	{ Id = "heater", Number = 24, Group = "Cooling", Level = 1, Zones = { "Front" }, Factory = "heater", Barn = good("Fitted") },
	{ Id = "battery", Number = 25, Group = "Electrics", Level = 1, Zones = { "Front" }, Factory = "battery_std", Barn = broken("Box", "frozen and cracked") },
	{ Id = "loom", Number = 26, Group = "Electrics", Level = 1, Zones = { "Front" }, Factory = "loom", Barn = good("Fitted") },
	{ Id = "starter", Number = 27, Group = "Electrics", Level = 3, Zones = { "Front" }, FitFirst = { "clutch" }, IsOnEngine = true, Factory = "starter", Barn = broken("Box", "seized") },
	{ Id = "alternator", Number = 28, Group = "Electrics", Level = 3, Zones = { "Front" }, FitFirst = { "waterpump" }, IsOnEngine = true, Factory = "alternator", Barn = MISSING },
	{ Id = "headlights", Number = 29, Group = "Electrics", Level = 1, Zones = { "Front" }, Factory = "headlights", Barn = MISSING },
	{ Id = "rearlights", Number = 30, Group = "Electrics", Level = 1, Zones = { "Rear" }, Factory = "rearlights", Barn = MISSING },
	{ Id = "wipers", Number = 31, Group = "Electrics", Level = 2, Zones = { "Front", "Roof" }, FitFirst = { "windscreen" }, Factory = "wipers", Barn = MISSING },
	{ Id = "master", Number = 32, Group = "Brakes", Level = 1, Zones = { "Front" }, Factory = "master_cyl", Barn = MISSING },
	{ Id = "brakelines", Number = 33, Group = "Brakes", Level = 2, Zones = { "Under" }, FitFirst = { "master" }, Factory = "brakelines", Barn = broken("Fitted", "rusted") },
	{ Id = "brakes_r", Number = 34, Group = "Brakes", Level = 2, Zones = { "Rear" }, FitFirst = { "axle" }, Factory = "brakes_rear", Barn = good("Fitted") },
	{ Id = "handbrake", Number = 35, Group = "Brakes", Level = 3, Zones = { "Under" }, FitFirst = { "brakes_r" }, Factory = "handbrake", Barn = MISSING },
	{ Id = "corner_fl", Number = 36, Group = "Suspension", Level = 1, Zones = { "Front", "Side" }, Factory = "corner_front", Barn = good("Fitted") },
	{ Id = "corner_fr", Number = 37, Group = "Suspension", Level = 1, Zones = { "Front", "Side" }, Factory = "corner_front", Barn = broken("Fitted", "leaking strut and sticking brake") },
	{ Id = "shocks_r", Number = 38, Group = "Suspension", Level = 2, Zones = { "Rear" }, FitFirst = { "axle" }, Factory = "shocks_rear", Barn = MISSING },
	{ Id = "rack", Number = 39, Group = "Suspension", Level = 1, Zones = { "Front" }, Factory = "rack", Barn = good("Fitted") },
	{ Id = "wheel_steer", Number = 40, Group = "Suspension", Level = 2, Zones = { "Cabin" }, FitFirst = { "rack" }, Factory = "wheel_steer", Barn = MISSING },
	{ Id = "bonnet", Number = 41, Group = "Body", Level = 1, Zones = { "Front", "Roof" }, Factory = "bonnet_steel", Barn = MISSING },
	{ Id = "door_l", Number = 42, Group = "Body", Level = 1, Zones = { "Side" }, Factory = "door", Barn = good("Fitted") },
	{ Id = "door_r", Number = 43, Group = "Body", Level = 1, Zones = { "Side" }, Factory = "door", Barn = MISSING },
	{ Id = "bumper_f", Number = 44, Group = "Body", Level = 1, Zones = { "Front" }, Factory = "bumper_front", Barn = MISSING },
	{ Id = "bumper_r", Number = 45, Group = "Body", Level = 1, Zones = { "Rear" }, Factory = "bumper_rear", Barn = MISSING },
	{ Id = "windscreen", Number = 46, Group = "Body", Level = 1, Zones = { "Front", "Roof" }, Factory = "windscreen", Barn = broken("Fitted", "cracked") },
	{ Id = "seat_d", Number = 47, Group = "Interior", Level = 1, Zones = { "Cabin" }, Factory = "seat_front", Barn = good("Box") },
	{ Id = "seat_p", Number = 48, Group = "Interior", Level = 1, Zones = { "Cabin" }, Factory = "seat_front", Barn = MISSING },
	{ Id = "seat_r", Number = 49, Group = "Interior", Level = 1, Zones = { "Cabin" }, Factory = "seat_rear", Barn = MISSING },
	{ Id = "dash", Number = 50, Group = "Interior", Level = 2, Zones = { "Cabin" }, FitFirst = { "loom" }, Factory = "dash", Barn = good("Fitted") },
	{ Id = "radio", Number = 51, Group = "Interior", Level = 3, Zones = { "Cabin" }, FitFirst = { "dash" }, Factory = "radio", Barn = MISSING },
	{ Id = "wheel_fl", Number = 52, Group = "Wheels", Level = 2, Zones = { "Front", "Side" }, FitFirst = { "corner_fl" }, Factory = "wheel_steel", Barn = good("Wall", "old summer tyres") },
	{ Id = "wheel_fr", Number = 53, Group = "Wheels", Level = 2, Zones = { "Front", "Side" }, FitFirst = { "corner_fr" }, Factory = "wheel_steel", Barn = good("Wall", "old summer tyres") },
	{ Id = "wheel_rl", Number = 54, Group = "Wheels", Level = 3, Zones = { "Rear", "Side" }, FitFirst = { "brakes_r" }, Factory = "wheel_steel", Barn = good("Wall", "old summer tyres") },
	{ Id = "wheel_rr", Number = 55, Group = "Wheels", Level = 3, Zones = { "Rear", "Side" }, FitFirst = { "brakes_r" }, Factory = "wheel_steel", Barn = good("Wall", "old summer tyres") },
	-- The slots upgrades bring. Their groups, and some fit-first slots, are
	-- best guesses (docs/specs/setup.md, questions 4 and 5).
	{ Id = "arb", Group = "Suspension", Level = 2, Zones = { "Under" } },
	{ Id = "lightbar", Group = "Electrics", Level = 1, Zones = { "Roof" } },
	{ Id = "harness_d", Group = "Interior", Level = 2, Zones = { "Cabin" }, FitFirst = { "seat_d" } },
	{ Id = "harness_p", Group = "Interior", Level = 2, Zones = { "Cabin" }, FitFirst = { "seat_p" } },
	{ Id = "extinguisher", Group = "Interior", Level = 1, Zones = { "Cabin" } },
	{ Id = "blockheater", Group = "Engine", Level = 2, Zones = { "Front" }, FitFirst = { "block" }, IsOnEngine = true },
	{ Id = "grille", Group = "Body", Level = 2, Zones = { "Front" }, FitFirst = { "bumper_f" } },
	{ Id = "skidplate", Group = "Body", Level = 1, Zones = { "Under" } },
	{ Id = "gauges", Group = "Interior", Level = 3, Zones = { "Cabin" }, FitFirst = { "dash" } },
}
-- stylua: ignore end

const TypeList: { PartType } = {}
for _, spec in KETTU_TYPES do
	table.insert(TypeList, partType(spec))
end
for _, spec in UPGRADE_TYPES do
	table.insert(TypeList, upgrade(partType(spec)))
end
const ThingList: { PartType } = {}
for _, spec in THING_TYPES do
	table.insert(ThingList, partType(spec))
end
const Types: { [string]: PartType? } = {}
for _, list in { TypeList, ThingList } do
	for _, part in list do
		Types[part.Id] = part
	end
end

const SlotList: { Slot } = {}
const Slots: { [string]: Slot? } = {}
for _, spec in SLOT_LIST do
	local newSlot = slot(spec)
	table.insert(SlotList, newSlot)
	Slots[spec.Id] = newSlot
end

return {
	-- Every part type: the Kettu's own, then the upgrades.
	TypeList = TypeList,
	-- What fits on no car, such as a jerrycan.
	ThingList = ThingList,
	-- Both by their ids.
	Types = Types,
	-- Every slot in file 01's order, then the slots upgrades bring.
	SlotList = SlotList,
	Slots = Slots,
}
