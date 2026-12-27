--!strict

--[[
	What jobs pay and their limits, copied from file 03, sections 6 and 8.5.
	Pay is in dalers (D) for one player; crewPay adds the crew rule. The logs for
	the shop are not in file 03 but in docs/specs/firewood-job.md.

	Job ids are stored in saved farms, so they stay as they are once a farm has
	saved them. A new job gets a new id.
]]

export type Job = {
	Id: string,
	Name: string,
	Giver: string,
	Unlocks: string, -- in words; the system that runs the job checks it
	-- The job table's pay for one player, lowest and highest; nil when paid
	-- by weight.
	Pay: { number }?,
	-- The real time it takes, shortest and longest; nil when it takes any
	-- time.
	Minutes: { number }?,
	-- The job table's limit per work day, in words; the numbers are in the
	-- job's own table.
	Limit: string,
	-- A job finished sooner pays nothing (file 03, section 8.5). Only the
	-- letters pay then too, once this time is over.
	MinSeconds: number?,
}

local Module = {}

const LIST: { Job } = {
	{
		Id = "starter",
		Name = "Starter job",
		Giver = "Mirja's job board",
		Unlocks = "Every new player's first job",
		Pay = { 80, 80 },
		Minutes = { 3, 3 },
		-- File 07: after the first time the letters come back every morning, so
		-- nobody gets stuck without money.
		Limit = "1 round per in-game day",
		MinSeconds = 90,
	},
	{
		Id = "logs",
		Name = "Logs for the shop",
		Giver = "Mirja's job board",
		Unlocks = "After the starter job",
		Pay = { 80, 80 },
		Minutes = { 4, 6 },
		Limit = "1 round per in-game day",
	},
	{
		Id = "firewood",
		Name = "Firewood",
		Giver = "Ritva",
		Unlocks = "After the starter job",
		Pay = { 150, 250 },
		Minutes = { 6, 10 },
		Limit = "3 orders",
		MinSeconds = 180,
	},
	{
		Id = "snow",
		Name = "Snow clearing",
		Giver = "Pekka",
		Unlocks = "Driveways after Act 1, roads in Act 2",
		Pay = { 100, 200 },
		Minutes = { 6, 8 },
		Limit = "3 routes",
		MinSeconds = 150,
	},
	{
		Id = "mail",
		Name = "Morning mail",
		Giver = "Mr Sjöberg",
		Unlocks = "After the starter job",
		Pay = { 120, 150 },
		Minutes = { 4, 6 },
		Limit = "1 round per in-game day",
		MinSeconds = 150,
	},
	{
		Id = "towing",
		Name = "Towing and rescue",
		Giver = "Bengt",
		Unlocks = "After the starter job",
		Pay = { 80, 150 },
		Minutes = { 3, 5 },
		Limit = "6 tows, 3 paid rescues",
		MinSeconds = 45,
	},
	{
		Id = "fishing",
		Name = "Ice fishing",
		Giver = "Eino",
		Unlocks = "Talk to Eino",
		Pay = { 50, 150 }, -- a relaxed trip
		Minutes = { 10, 10 },
		Limit = "15 fish at full price",
	},
	{
		Id = "scrap",
		Name = "Scrap",
		Giver = "Bengt",
		Unlocks = "Halvor's note 6",
		Limit = "500 D at full price",
	},
	{
		Id = "errands",
		Name = "Mrs Aho's errands",
		Giver = "Mrs Aho",
		Unlocks = "Her first call",
		Pay = { 60, 120 }, -- plus buns
		Minutes = { 3, 6 },
		Limit = "2 errands",
	},
	{
		Id = "neighbours",
		Name = "Neighbours' cars",
		Giver = "Oskari",
		Unlocks = "Road legal and the [MECHANIC] update",
		Pay = { 200, 400 },
		Minutes = { 10, 10 },
		Limit = "2 cars",
	},
}

const BY_ID: { [string]: Job? } = {}
for _, job in LIST do
	BY_ID[job.Id] = job
end

-- The rules for all jobs (file 03, sections 6.1 and 8.5).
const RULES = {
	-- Each extra helper adds this share of the pay, split equally.
	HelperShare = 0.5,
	HelperStuds = 200, -- a helper stays within this distance of the job
	HelperTimeShare = 0.5, -- for this share of its time,
	HelperActionShare = 0.2, -- or does this share of its actions
	AbandonedSeconds = 60, -- an abandoned job goes back to the board
	IdleNoPaySeconds = 120, -- no pay after this long without input
	IdleFailSeconds = 300, -- and the job fails
	DailyFavour = 100, -- on the first finished job of each real day
	-- D from jobs in one real day; after that, job pay halves.
	HalfPayAfter = 6000,
}

type Order = {
	Id: string,
	Bundles: number,
	Pay: number,
	Minutes: number,
	IsNorthpoint: boolean,
}

const FIREWOOD = {
	Orders = {
		{ Id = "small", Bundles = 2, Pay = 150, Minutes = 6, IsNorthpoint = false },
		{ Id = "medium", Bundles = 3, Pay = 200, Minutes = 8, IsNorthpoint = false },
		{ Id = "large", Bundles = 5, Pay = 250, Minutes = 10, IsNorthpoint = false },
		-- The Northpoint warming hut, over the Ice Road, from Act 2.
		{ Id = "northpoint", Bundles = 3, Pay = 400, Minutes = 10, IsNorthpoint = true },
	} :: { Order },
	PerWorkDay = 3,
	PerWorkDayMild = 1, -- in mild weather
	NorthpointPerWorkDay = 1,
	TipShare = 0.15, -- delivered within TipMinutes
	TipMinutes = 6,
	LateShare = 0.25, -- taken off after LateMinutes
	LateMinutes = 12,
	ColdShare = 0.2, -- below ColdBelow °C
	ColdBelow = -20,
	ColdSnapShare = 0.5,
}

const SNOW = {
	Routes = {
		{ Id = "driveways_4", Pay = 100 },
		{ Id = "driveways_6", Pay = 150 },
		{ Id = "road_short", Pay = 150 }, -- from Act 2: W1 to W3 or E1 to E3
		{ Id = "road_long", Pay = 200 }, -- from Act 2: W6 to W9 or E7 to E10
	},
	-- The share of the pay by how much was cleared, in %: the first row it
	-- reaches.
	Shares = {
		{ Cleared = 90, Share = 1 },
		{ Cleared = 70, Share = 0.75 },
		{ Cleared = 0, Share = 0.5 },
	},
	HitCost = 10, -- each mailbox or fence hit
	HitCostMost = 30,
	PerWorkDay = 3,
	-- Routes Pekka offers after a blizzard pay this share more.
	BlizzardShare = 0.5,
}

const STARTER = {
	Letters = 6, -- one for each mailbox in the village
}

const LOGS = {
	Count = 8,
	PayEach = 10, -- as soon as a log lies at the shop
}

const MAIL = {
	OnTime = 150, -- finished by 10:00: 120 plus 30 on time
	Late = 120, -- finished 10:00 to 12:00
	-- Not done by 12:00: for each delivery made, and the round ends.
	PerDelivery = 8,
	StormBonus = 50, -- a blizzard blows while you carry the bag
}

const TOWING = {
	Calls = {
		{ Id = "shallow", Pay = 80 }, -- a shallow ditch: any car and a tow rope
		-- A deep ditch: the van, Tuisku or a plow truck.
		{ Id = "deep", Pay = 120 },
		{ Id = "garage", Pay = 150 }, -- a tow to Oskari's
		{ Id = "rescue", Pay = 80 }, -- another crew's car, paid by the game
	},
	PerWorkDay = 6, -- tows
	RescuesPerWorkDay = 3, -- paid rescues
}

const FISHING = {
	Fish = {
		{ Id = "perch", Pay = 8 },
		{ Id = "whitefish", Pay = 15 },
		{ Id = "burbot", Pay = 20 },
		{ Id = "pike", Pay = 25 },
		{ Id = "big_mauno", Pay = 300 }, -- once per player
	},
	FullPriceFish = 15, -- per work day; then prices halve
	AfterShare = 0.5,
}

const SCRAP = {
	PerKg = {
		Steel = 1.2,
		Aluminium = 3,
		Copper = 6,
	},
	OldBattery = 15, -- each
	FullPricePerWorkDay = 500, -- D; then Bengt pays AfterShare
	AfterShare = 0.25,
}

const ERRANDS = {
	List = {
		{ Id = "shopping", Pay = 60, Buns = 1, IsWeekly = false },
		{ Id = "woodbox", Pay = 90, Buns = 2, IsWeekly = false },
		{ Id = "roof", Pay = 100, Buns = 2, IsWeekly = false },
		{ Id = "ride", Pay = 70, Buns = 1, IsWeekly = false },
		{ Id = "kaneli", Pay = 60, Buns = 3, IsWeekly = false },
		{ Id = "parcel", Pay = 60, Buns = 1, IsWeekly = false },
		-- Once per in-game week.
		{ Id = "spring_clean", Pay = 120, Buns = 3, IsWeekly = true },
	},
	PerWorkDay = 2,
}

const NEIGHBOURS = {
	UsedPartBonus = 50, -- for fitting a used part from your shelf
	PerWorkDay = 2,
}

Module.List = LIST
Module.ById = BY_ID
Module.Rules = RULES
Module.Starter = STARTER
Module.Firewood = FIREWOOD
Module.Snow = SNOW
Module.Logs = LOGS
Module.Mail = MAIL
Module.Towing = TOWING
Module.Fishing = FISHING
Module.Scrap = SCRAP
Module.Errands = ERRANDS
Module.Neighbours = NEIGHBOURS

--[[
	A crew's pay for a job that pays one player `pay`: each extra helper adds
	50%, and the crew splits the total equally. Returns the total and each
	player's share, in whole dalers. A share is rounded down, so a crew of three
	gets 1 D less than the total of a 200 D job.
]]
function Module.crewPay(pay: number, crewSize: number): (number, number)
	local total = pay * (1 + RULES.HelperShare * (crewSize - 1))
	return total, total // crewSize
end

return Module
