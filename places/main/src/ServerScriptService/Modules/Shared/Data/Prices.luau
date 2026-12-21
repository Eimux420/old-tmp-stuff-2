--!strict

--[[
	What things cost, in dalers (D), copied from files 01 to 03: the things you
	buy, Oskari's services, fuel and fees, police fines, races and Bengt's used
	prices. Car parts are not repeated here: their new price is in Parts.

	Item ids are stored in saved farms, so they stay as they are once a farm
	has saved them. A new item gets a new id.
]]

export type Seller =
	"Mirja" -- Mirja's shop
	| "Cafe" -- Mirja's café
	| "Oskari" -- Oskari's garage
	| "Catalogue" -- the post office catalogue: arrives at the next delivery
	| "Eino" -- Eino's hut
	| "Greta" -- Greta's hut: racing parts once the car is road legal
	| "Bengt" -- Bengt's scrapyard: used parts
	| "Sawmill"
	| "Pekka" -- Pekka's depot

export type Kind =
	"Tool"
	| "Fluid"
	| "Consumable"
	| "Kit"
	| "RacingGear"
	| "CarExtra"
	| "Food"
	| "Drink"
	| "Clothing"
	| "Supply"
	| "Fishing"
	| "FarmUpgrade"

export type Item = {
	Id: string,
	Name: string,
	Kind: Kind,
	Price: number,
	Sellers: { Seller },
	Most: number?, -- how many a farm may own, when there is a limit
}

export type Race = {
	Id: string,
	Name: string,
	Entry: number,
	Prizes: { number }, -- 1st, 2nd and 3rd
}

local Module = {}

const SELLERS: { Seller } =
	{ "Mirja", "Cafe", "Oskari", "Catalogue", "Eino", "Greta", "Bengt", "Sawmill", "Pekka" }

local function item(
	kind: Kind,
	id: string,
	name: string,
	price: number,
	sellers: { Seller },
	most: number?
): Item
	return { Id = id, Name = name, Kind = kind, Price = price, Sellers = sellers, Most = most }
end

-- Tools and workshop items, fluids, consumables and rebuild kits come from file
-- 01 (sections 5.3, 6.1, 6.3 and 9.3), racing gear and car extras from file 01,
-- section 11.1, food, drink, clothing and supplies from file 02 (section 6),
-- and fishing gear and farm upgrades from file 03 (sections 6.7 and 4.4).
-- Bengt also sells used winter tyres, at his used price.
const LIST: { Item } = {
	item("Tool", "wrench", "Adjustable wrench (a spare)", 20, { "Oskari" }),
	item("Tool", "socket_set", "Socket set", 120, { "Oskari" }),
	item("Tool", "ratchet", "Ratchet", 150, { "Oskari" }),
	item("Tool", "torch", "Torch", 25, { "Mirja" }),
	item("Tool", "jumper_cables", "Jumper cables", 35, { "Mirja" }),
	item("Tool", "shovel", "Shovel", 30, { "Mirja" }),
	item("Tool", "scraper", "Ice scraper", 5, { "Mirja" }),
	item("Tool", "tow_rope", "Tow rope", 40, { "Mirja" }),
	item("Tool", "jerry_can", "Jerry can, 20 L, empty", 40, { "Mirja" }),

	item("Fluid", "oil_winter", "Winter oil 5W-30, 4 L", 45, { "Mirja", "Oskari" }),
	item("Fluid", "oil_summer", "Summer oil 20W-50, 4 L", 30, { "Mirja", "Oskari" }),
	item("Fluid", "oil_filter", "Oil filter", 15, { "Mirja", "Oskari" }),
	item("Fluid", "coolant", "Coolant, ready mix, 5 L", 40, { "Mirja" }),
	item("Fluid", "brake_fluid", "Brake fluid, 0.5 L", 15, { "Mirja" }),
	item("Fluid", "washer_fluid", "Washer fluid, winter mix, 2 L", 12, { "Mirja" }),
	item("Fluid", "gear_oil", "Gear oil, 1 L", 25, { "Mirja" }),

	item("Consumable", "air_filter", "Air filter element", 12, { "Oskari" }),
	item("Consumable", "fan_belt", "Fan belt", 20, { "Oskari", "Mirja" }),
	item("Consumable", "brake_pads", "Front brake pads, pair", 30, { "Oskari" }),
	item("Consumable", "brake_shoes", "Rear brake shoes, pair", 30, { "Oskari" }),
	item("Consumable", "bulb", "Bulb", 8, { "Mirja" }),
	item("Consumable", "wiper_blades", "Wiper blades", 10, { "Mirja" }),
	item("Consumable", "tyre_winter", "Winter tyre", 75, { "Oskari" }),
	item("Consumable", "tyre_studded", "Studded tyre", 150, { "Oskari", "Greta" }),
	item("Consumable", "snow_chains", "Snow chains, pair", 60, { "Mirja" }),
	item("Consumable", "de_icer", "De-icer", 10, { "Mirja" }),
	item("Consumable", "grit_bag", "Grit bag", 8, { "Mirja" }),
	item("Consumable", "sandbag", "Sandbag, 25 kg", 10, { "Mirja" }),
	item("Consumable", "premix", "Two-stroke premix, 5 L", 30, { "Mirja" }),

	item("Kit", "kit_engine", "Engine kit", 120, { "Oskari" }),
	item("Kit", "kit_drivetrain", "Drivetrain kit", 90, { "Oskari" }),
	item("Kit", "kit_suspension", "Suspension kit", 50, { "Oskari" }),
	item("Kit", "kit_brake", "Brake kit", 40, { "Oskari" }),
	item("Kit", "kit_electrical", "Electrical kit", 40, { "Oskari" }),
	item("Kit", "kit_general", "General kit", 30, { "Oskari" }),

	item("RacingGear", "helmet", "Racing helmet", 250, { "Greta" }),
	item("RacingGear", "race_studs", "Race studs, per tyre", 160, { "Greta" }),

	-- Values on the rear axle record, not parts (file 01, section 14.1).
	item("CarExtra", "lsd", "Limited-slip differential", 900, { "Greta" }),
	item("CarExtra", "quick_change", "Quick-change gears", 600, { "Greta" }),
	item("CarExtra", "final_drive", "Final drive gears, one ratio", 250, { "Greta" }),

	item("Food", "rye_bread", "Rye bread, 4 slices", 12, { "Mirja" }),
	item("Food", "crispbread", "Crispbread, 8 pieces", 10, { "Mirja" }),
	item("Food", "porridge", "Oat porridge, 5 portions", 15, { "Mirja" }),
	item("Food", "sausages", "Sausages, 4", 18, { "Mirja" }),
	item("Food", "pea_soup", "Pea soup, tin", 14, { "Mirja" }),
	item("Food", "smoked_fish", "Smoked fish", 12, { "Eino" }),
	item("Food", "chocolate", "Chocolate bar", 5, { "Mirja" }),
	item("Food", "cinnamon_bun", "Cinnamon bun", 6, { "Cafe" }),
	item("Food", "meat_pie", "Meat pie, hot", 18, { "Cafe" }),
	item("Food", "lunch", "Lunch of the day", 28, { "Cafe" }),

	item("Drink", "water_bottle", "Water bottle", 8, { "Mirja" }),
	item("Drink", "lingonberry_juice", "Lingonberry juice", 7, { "Mirja" }),
	item("Drink", "milk", "Milk", 6, { "Mirja" }),
	item("Drink", "coffee_pack", "Coffee, 10 cups", 20, { "Mirja" }),
	item("Drink", "tea_pack", "Tea, 10 cups", 15, { "Mirja" }),
	item("Drink", "cocoa_pack", "Hot cocoa, 10 cups", 25, { "Mirja" }),
	item("Drink", "coffee_cup", "Coffee, a cup", 5, { "Cafe" }),
	item("Drink", "tea_cup", "Tea, a cup", 4, { "Cafe" }),
	item("Drink", "cocoa_cup", "Hot cocoa, a cup", 6, { "Cafe" }),
	item("Drink", "thermos_coffee", "Thermos fill, coffee", 15, { "Cafe" }),
	item("Drink", "thermos_tea", "Thermos fill, tea", 15, { "Cafe" }),
	item("Drink", "thermos_cocoa", "Thermos fill, hot cocoa", 20, { "Cafe" }),

	item("Clothing", "work_jacket", "Old work jacket", 40, { "Oskari" }),
	item("Clothing", "work_gloves", "Work gloves", 10, { "Oskari" }),
	item("Clothing", "rubber_boots", "Rubber boots", 20, { "Mirja" }),
	item("Clothing", "knit_hat", "Knit hat", 25, { "Mirja" }),
	item("Clothing", "trapper_hat", "Trapper hat", 70, { "Eino" }),
	item("Clothing", "wool_scarf", "Wool scarf", 30, { "Mirja" }),
	item("Clothing", "wool_sweater", "Wool sweater", 60, { "Mirja" }),
	item("Clothing", "winter_jacket", "Winter jacket", 150, { "Mirja" }),
	item("Clothing", "down_parka", "Down parka", 280, { "Catalogue" }),
	item("Clothing", "coverall", "Insulated coverall", 170, { "Oskari" }),
	item("Clothing", "wool_mittens", "Wool mittens", 25, { "Mirja" }),
	item("Clothing", "lined_gloves", "Lined work gloves", 50, { "Oskari" }),
	item("Clothing", "snow_trousers", "Snow trousers", 110, { "Mirja" }),
	item("Clothing", "winter_boots", "Felt-lined winter boots", 120, { "Mirja" }),

	item("Supply", "firewood_bundle", "Firewood bundle, 6 logs", 15, { "Mirja", "Sawmill" }),
	item("Supply", "kindling", "Kindling, 10", 5, { "Mirja" }),
	item("Supply", "matches", "Matches, box of 20", 5, { "Mirja" }),
	item("Supply", "fire_steel", "Fire steel", 40, { "Eino" }),
	item("Supply", "heat_pack", "Heat pack", 10, { "Mirja", "Oskari" }),
	item("Supply", "thermos", "Thermos", 45, { "Mirja" }),
	item("Supply", "ice_claws", "Ice claws", 35, { "Eino" }),
	item("Supply", "throw_rope", "Throw rope", 20, { "Eino" }),
	item("Supply", "sleeping_bag", "Sleeping bag", 60, { "Catalogue" }),

	item("Fishing", "auger", "Ice auger", 80, { "Eino" }),
	item("Fishing", "fishing_rod", "Fishing rod", 40, { "Eino" }),
	item("Fishing", "bait", "Bait, 10", 5, { "Eino", "Mirja" }),

	item("FarmUpgrade", "garage_heater", "Garage heater", 250, { "Oskari" }),
	item("FarmUpgrade", "barn_insulation", "Barn insulation", 400, { "Catalogue" }),
	item("FarmUpgrade", "workbench", "Workbench", 400, { "Oskari" }),
	item("FarmUpgrade", "car_lift", "Car lift", 1500, { "Oskari" }),
	item("FarmUpgrade", "compressor", "Compressor with impact gun", 1000, { "Oskari" }),
	item("FarmUpgrade", "parts_rack", "Parts rack", 350, { "Oskari" }),
	item("FarmUpgrade", "better_stove", "Better stove", 500, { "Catalogue" }),
	item("FarmUpgrade", "house_insulation", "House insulation", 300, { "Catalogue" }),
	item("FarmUpgrade", "sauna_stove", "Sauna stove", 200, { "Catalogue" }),
	item("FarmUpgrade", "extra_shelf", "Extra shelf", 150, { "Catalogue" }, 3),
	item("FarmUpgrade", "yard_light", "Yard light", 120, { "Catalogue" }),
	item("FarmUpgrade", "snow_blower", "Snow blower", 800, { "Pekka" }),
}

const ITEMS: { [string]: Item } = {}
for _, entry in LIST do
	ITEMS[entry.Id] = entry
end

-- Oskari's services (file 01, section 9.4).
const SERVICES = {
	RepairNextMorning = 0.4, -- share of the part's new price, to 85% condition, ready the next morning
	RepairWhileYouWait = 0.6,
	RepairTo = 85,
	FitOrRemove = 20, -- per part
	BodyRepair = 150, -- every panel in one crash zone to 85%
	Alignment = 60,
	TyreFitting = 10, -- per tyre; free with his new tyres
	FactoryTune = 50,
	Diagnostic = 25,
	BatteryCharge = 15,
	TopUp = 10, -- on top of the fluid's own price
	FinalDriveChange = 100, -- labour, on top of the gears
	RollCageFitting = 300,
	RoadCheck = 150, -- a sticker for 30 in-game days
	RoadRecheck = 30, -- the failed items again, within 3 in-game days
}

-- Fuel and fees (file 03, section 8.1).
const FEES = {
	Petrol = 2.5, -- a litre
	Diesel = 2.2, -- a litre
	DrumLitres = 10, -- free Northpoint fuel, per player per in-game day
	Bus = 10,
	LandTow = 150,
	LakeRecoveryLight = 350, -- the Kettu, the van or a snowmobile
	LakeRecoveryTuisku = 450,
	LakeRecoveryKickSled = 20,
	LakeRecoveryJobTruck = 0, -- free, but the job fails
	HealthBillShare = 0.1, -- of the player's cash
	HealthBillLeast = 20,
	HealthBillMost = 250,
	HoldShare = 0.1, -- of a part's price, to keep it at Bengt's for 1 real day
	HoldsMost = 2,
}

-- What a player owes for tows, lake recovery and fines they could not pay
-- (file 03, section 8.1).
const SLATE = {
	Most = 500,
	JobPayShare = 0.5, -- of each job payment, until the slate is clear
}

-- Police fines (file 03, section 7).
const FINES = {
	NoSticker = 60,
	Speeding = 25, -- up to 20 km/h over
	SpeedingFast = 50, -- more than 20 km/h over
	Lights = 20, -- off or broken in the dark or in snowfall
	SummerTyres = 30,
	LoudExhaust = 25,
	Rider = 15, -- each rider outside a seat
	RidersMost = 45,
	FrostedWindscreen = 20,
	MostPerWorkDay = 150, -- per player
}

-- Race entries and prizes (file 03, section 9.2).
const RACES: { Race } = {
	{ Id = "weekday_stock", Name = "Weekday Stock", Entry = 40, Prizes = { 220, 130, 70 } },
	{ Id = "weekday_modified", Name = "Weekday Modified", Entry = 80, Prizes = { 420, 250, 130 } },
	{ Id = "weekday_open", Name = "Weekday Open", Entry = 150, Prizes = { 600, 350, 180 } },
	{ Id = "weekend_stock", Name = "Weekend Stock", Entry = 80, Prizes = { 800, 450, 250 } },
	{
		Id = "weekend_modified",
		Name = "Weekend Modified",
		Entry = 150,
		Prizes = { 1400, 800, 400 },
	},
	{ Id = "weekend_open", Name = "Weekend Open", Entry = 250, Prizes = { 2500, 1400, 700 } },
	{ Id = "story_final", Name = "Story final", Entry = 0, Prizes = { 2500 } },
	{ Id = "time_attack", Name = "Time attack", Entry = 10, Prizes = { 50 } }, -- for beating Greta's marker lap
}

-- Bengt's buying and selling (file 03, sections 8.5 and 8.6).
const BENGT = {
	SellLeast = 40, -- the condition of the parts he sells, in %
	SellMost = 85,
	BuyShare = 0.2, -- he buys at 20% of new × condition, at least 5 D;
	BuyLeast = 5, -- how that rounds is not decided yet
}

Module.Sellers = SELLERS
Module.List = LIST
Module.Items = ITEMS
Module.Services = SERVICES
Module.Fees = FEES
Module.Slate = SLATE
Module.Fines = FINES
Module.Races = RACES
Module.Bengt = BENGT
Module.StartingCash = 300 -- every player's cash on their first join
Module.PaidRacesPerWorkDay = 3 -- races that pay prize money

--[[
	Bengt's price for a used part: new × (0.35 + 0.35 × condition), rounded to
	the nearest 5 D, with condition from 0 to 100. It is worked out in whole
	numbers, so a price that falls exactly between two steps of 5 always rounds up.
]]
function Module.usedPrice(newPrice: number, condition: number): number
	return math.floor((newPrice * (3500 + 35 * condition) + 25000) / 50000) * 5
end

return Module
