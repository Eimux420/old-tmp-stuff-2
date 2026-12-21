--!strict

--[[
	What jobs pay and their limits, copied from file 03, sections 6 and 8.5.
	Pay is in dalers (D) for one player; crewPay adds the crew rule.

	Job ids are stored in saved farms, so they stay as they are once a farm has
	saved them. A new job gets a new id.
]]

export type Job = {
	Id: string,
	Name: string,
	Giver: string,
	Unlocks: string, -- in words; the system that runs the job checks it
	Pay: { number }?, -- the job table's pay for one player, lowest and highest; nil when paid by weight
	Minutes: { number }?, -- the real time it takes, shortest and longest; nil when it takes any time
	Limit: string, -- the job table's limit per work day, in words; the numbers are in the job's own table
	MinSeconds: number?, -- a job finished sooner pays nothing (file 03, section 8.5)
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
		Limit = "Once per player",
		MinSeconds = 90,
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

const BY_ID: { [string]: Job } = {}
for _, job in LIST do
	BY_ID[job.Id] = job
end

-- The rules for all jobs (file 03, sections 6.1 and 8.5).
const RULES = {
	HelperShare = 0.5, -- each extra helper adds this share of the pay, split equally
	HelperStuds = 200, -- a helper stays within this distance of the job
	HelperTimeShare = 0.5, -- for this share of its time,
	HelperActionShare = 0.2, -- or does this share of its actions
	AbandonedSeconds = 60, -- an abandoned job goes back to the board
	IdleNoPaySeconds = 120, -- no pay after this long without input
	IdleFailSeconds = 300, -- and the job fails
	DailyFavour = 100, -- on the first finished job of each real day
	HalfPayAfter = 6000, -- D from jobs in one real day; after that, job pay halves
}

-- The starter job: 6 letters posted, or 1 firewood bundle carried into the
-- Health Centre's woodbox.
const STARTER = {
	Pay = 80,
	Letters = 6,
	Bundles = 1,
}

type Order = { Id: string, Bundles: number, Pay: number, Minutes: number, Northpoint: boolean }

const FIREWOOD = {
	Orders = {
		{ Id = "small", Bundles = 2, Pay = 150, Minutes = 6, Northpoint = false },
		{ Id = "medium", Bundles = 3, Pay = 200, Minutes = 8, Northpoint = false },
		{ Id = "large", Bundles = 5, Pay = 250, Minutes = 10, Northpoint = false },
		-- The Northpoint warming hut, over the Ice Road, from Act 2.
		{ Id = "northpoint", Bundles = 3, Pay = 400, Minutes = 10, Northpoint = true },
	} :: { Order },
	PerWorkDay = 3,
	PerWorkDayMild = 1, -- in mild weather
	NorthpointPerWorkDay = 1,
	TipShare = 0.15, -- delivered within TipMinutes
	TipMinutes = 6,
	LateShare = 0.25, -- taken off after LateMinutes
	LateMinutes = 12,
	CancelMinutes = 24, -- the order is cancelled, with no other penalty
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
	-- The share of the pay by how much was cleared, in %: the first row it reaches.
	Shares = {
		{ Cleared = 90, Share = 1 },
		{ Cleared = 70, Share = 0.75 },
		{ Cleared = 0, Share = 0.5 },
	},
	HitCost = 10, -- each mailbox or fence hit
	HitCostMost = 30,
	TruckMinutes = 10, -- a job truck not back by then ends the job
	PerWorkDay = 3,
	-- Routes Pekka offers each crew: on clear days, in snowfall, and after a
	-- blizzard, when they pay BlizzardShare more.
	OffersClear = 1,
	OffersSnowfall = 2,
	OffersAfterBlizzard = 3,
	BlizzardShare = 0.5,
}

const MAIL = {
	OnTime = 150, -- finished by 10:00: 120 plus 30 on time
	Late = 120, -- finished 10:00 to 12:00
	PerDelivery = 8, -- not done by 12:00: for each delivery made, and the round ends
	StormBonus = 50, -- a blizzard blows while you carry the bag
	Mailboxes = 12,
	Parcels = 2,
}

const TOWING = {
	Calls = {
		{ Id = "shallow", Pay = 80 }, -- a shallow ditch: any car and a tow rope
		{ Id = "deep", Pay = 120 }, -- a deep ditch: the van, Tuisku or a plow truck
		{ Id = "garage", Pay = 150 }, -- a tow to Oskari's
		{ Id = "rescue", Pay = 80 }, -- another crew's car, paid by the game
	},
	PerWorkDay = 6, -- tows
	RescuesPerWorkDay = 3, -- paid rescues
	RescueStuckSeconds = 20, -- a rescue counts once the car was stuck this long
	RescueMovedStuds = 30, -- and moved this far
	ReturnMinutes = 5, -- a call left this long goes back to the board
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
	Bucket = 12,
	BiteShare = 0.1, -- each crew member fishing within 30 studs
	BiteShareMost = 0.3,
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
		{ Id = "shopping", Pay = 60, Buns = 1, Weekly = false },
		{ Id = "woodbox", Pay = 90, Buns = 2, Weekly = false },
		{ Id = "roof", Pay = 100, Buns = 2, Weekly = false },
		{ Id = "ride", Pay = 70, Buns = 1, Weekly = false },
		{ Id = "kaneli", Pay = 60, Buns = 3, Weekly = false },
		{ Id = "parcel", Pay = 60, Buns = 1, Weekly = false },
		{ Id = "spring_clean", Pay = 120, Buns = 3, Weekly = true }, -- once per in-game week
	},
	PerWorkDay = 2,
}

const NEIGHBOURS = {
	UsedPartBonus = 50, -- for fitting a used part from your shelf
	TestDriveStuds = 500,
	PerWorkDay = 2,
}

Module.List = LIST
Module.ById = BY_ID
Module.Rules = RULES
Module.Starter = STARTER
Module.Firewood = FIREWOOD
Module.Snow = SNOW
Module.Mail = MAIL
Module.Towing = TOWING
Module.Fishing = FISHING
Module.Scrap = SCRAP
Module.Errands = ERRANDS
Module.Neighbours = NEIGHBOURS

--[[
	A crew's pay for a job that pays one player `pay`: each extra helper adds
	50%, and the crew splits the total equally. Returns the total and each
	player's share, unrounded: no design file says yet how cash rounds
	(docs/specs/setup.md, question 7).
]]
function Module.crewPay(pay: number, crewSize: number): (number, number)
	local total = pay * (1 + RULES.HelperShare * (crewSize - 1))
	return total, total / crewSize
end

return Module
