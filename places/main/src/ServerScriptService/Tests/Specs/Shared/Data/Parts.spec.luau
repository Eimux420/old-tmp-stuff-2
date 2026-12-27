--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

type Totals = {
	Parts: number,
	Bolts: number,
	Good: number,
	Broken: number,
	Missing: number,
	New: number,
	Cheap: number,
}

-- File 01, section 3, "Totals by group", one row per group like the design
-- table.
-- stylua: ignore
const TOTALS: { [string]: Totals } = {
	Engine = { Parts = 13, Bolts = 56, Good = 5, Broken = 4, Missing = 4, New = 1405, Cheap = 820 },
	Drivetrain = { Parts = 4, Bolts = 20, Good = 1, Broken = 1, Missing = 2, New = 990, Cheap = 295 },
	Fuel = { Parts = 3, Bolts = 10, Good = 0, Broken = 1, Missing = 2, New = 370, Cheap = 235 },
	Cooling = { Parts = 4, Bolts = 16, Good = 1, Broken = 1, Missing = 2, New = 425, Cheap = 265 },
	Electrics = { Parts = 7, Bolts = 17, Good = 1, Broken = 2, Missing = 4, New = 880, Cheap = 460 },
	Brakes = { Parts = 4, Bolts = 15, Good = 1, Broken = 1, Missing = 2, New = 360, Cheap = 265 },
	Suspension = { Parts = 5, Bolts = 19, Good = 2, Broken = 1, Missing = 2, New = 510, Cheap = 275 },
	Body = { Parts = 6, Bolts = 17, Good = 1, Broken = 1, Missing = 4, New = 880, Cheap = 555 },
	Interior = { Parts = 5, Bolts = 14, Good = 2, Broken = 0, Missing = 3, New = 370, Cheap = 175 },
	Wheels = { Parts = 4, Bolts = 16, Good = 4, Broken = 0, Missing = 0, New = 300, Cheap = 180 },
}

-- The same table's total row, for all 55 parts.
const ALL_PARTS: Totals =
	{ Parts = 55, Bolts = 200, Good = 18, Broken = 12, Missing = 25, New = 6490, Cheap = 3525 }

local function partTypeOf(id: string): Parts.PartType
	local partType = Parts.Types[id]
	assert(partType, `no part type {id}`)
	return partType
end

local function itemPrice(id: string): number
	local item = Prices.Items[id]
	assert(item, `no item {id}`)
	return item.Price
end

local function boltCount(partType: Parts.PartType): number
	local count = 0
	for _, group in partType.Bolts do
		count += group.Count
	end
	return count
end

-- The Kettu's own 55 slots, in file 01's order.
local function kettuSlots(): { Parts.Slot }
	local slots = {}
	for _, slot in Parts.SlotList do
		if slot.Number then
			table.insert(slots, slot)
		end
	end
	return slots
end

local function factoryType(slot: Parts.Slot): Parts.PartType
	return partTypeOf(slot.Factory :: string)
end

-- The cheap path's rules, under file 01's totals table.
local function cheapPrice(partType: Parts.PartType): number
	for _, find in partType.Finds do
		if find == "FactoryFixed" or find == "NorthpointFixed" then
			return 0
		end
	end
	local price = partType.Price :: number
	if partType.IsNewOnly or partType.Id == "battery_std" then
		return price
	end
	return Prices.usedPrice(price, 80)
end

local function emptyTotals(): Totals
	return { Parts = 0, Bolts = 0, Good = 0, Broken = 0, Missing = 0, New = 0, Cheap = 0 }
end

-- Counts one of the Kettu's slots the way file 01's totals table does.
local function addSlot(totals: Totals, slot: Parts.Slot)
	local partType = factoryType(slot)
	local barn = slot.Barn :: Parts.Barn
	totals.Parts += 1
	totals.Bolts += boltCount(partType)
	if barn.State == "Good" then
		totals.Good += 1
		return
	end
	if barn.State == "Broken" then
		totals.Broken += 1
	else
		totals.Missing += 1
	end
	totals.New += partType.Price :: number
	totals.Cheap += cheapPrice(partType)
end

-- The wheels are good, but they need 4 winter tyres.
local function addWinterTyres(totals: Totals)
	local tyre = itemPrice("tyre_winter")
	totals.New += 4 * tyre
	totals.Cheap += 4 * Prices.usedPrice(tyre, 80)
end

describe("Parts", function()
	it("has the Kettu's 55 slots, numbered 1 to 55, and 9 slots that upgrades bring", function()
		local numbers = {}
		local upgradeSlots = 0
		local upgradeSlotsWithFactoryParts = {}
		for _, slot in Parts.SlotList do
			local number = slot.Number
			if number then
				table.insert(numbers, number)
			else
				upgradeSlots += 1
				if slot.Factory then
					table.insert(upgradeSlotsWithFactoryParts, slot.Id)
				end
			end
		end
		table.sort(numbers)
		local oneTo55 = {}
		for number = 1, 55 do
			table.insert(oneTo55, number)
		end
		expect(numbers).toEqual(oneTo55)
		expect(upgradeSlots).toBe(9)
		expect(upgradeSlotsWithFactoryParts).toEqual({})
	end)

	it("has 49 part types for the Kettu's slots and 21 upgrades", function()
		local factoryTypes: { [string]: boolean? } = {}
		local typeCount = 0
		for _, slot in kettuSlots() do
			local id = slot.Factory :: string
			if not factoryTypes[id] then
				factoryTypes[id] = true
				typeCount += 1
			end
		end
		local upgrades = 0
		local factoryUpgrades = {}
		for _, partType in Parts.TypeList do
			if partType.IsUpgrade then
				upgrades += 1
				if factoryTypes[partType.Id] then
					table.insert(factoryUpgrades, partType.Id)
				end
			end
		end
		expect(typeCount).toBe(49)
		expect(upgrades).toBe(21)
		expect(factoryUpgrades).toEqual({})
	end)

	it("matches file 01's totals for every group", function()
		local found: { [string]: Totals? } = {}
		for _, slot in kettuSlots() do
			local totals = found[slot.Group] or emptyTotals()
			found[slot.Group] = totals
			addSlot(totals, slot)
		end
		addWinterTyres(found.Wheels :: Totals)

		expect(found).toEqual(TOTALS)
	end)

	it("matches file 01's total row for all 55 parts", function()
		local all = emptyTotals()
		for _, slot in kettuSlots() do
			addSlot(all, slot)
		end
		addWinterTyres(all)

		expect(all).toEqual(ALL_PARTS)
	end)

	it("weighs 528.8 kg for the 55 parts", function()
		local mass = 0
		for _, slot in kettuSlots() do
			mass += factoryType(slot).Mass
		end
		expect(mass).toBeCloseTo(528.8, 6)
	end)

	it("has 27 bolts on the good parts fitted when the barn opens", function()
		local bolts = 0
		for _, slot in kettuSlots() do
			local barn = slot.Barn :: Parts.Barn
			if barn.State == "Good" and barn.Place == "Fitted" then
				bolts += boltCount(factoryType(slot))
			end
		end
		expect(bolts).toBe(27)
	end)

	it("plugs 9 of the Kettu's own parts into the loom, which takes 9 plugs", function()
		local plugged: { [string]: boolean? } = {}
		local count = 0
		for _, slot in kettuSlots() do
			local partType = factoryType(slot)
			if partType.HasPlug and not plugged[partType.Id] then
				plugged[partType.Id] = true
				count += 1
			end
		end
		expect(count).toBe(9)
		expect(partTypeOf("loom").PlugCount).toBe(9)
	end)

	it("names only slots and part types that exist, in an order a rebuild can follow", function()
		local problems = {}
		for _, slot in Parts.SlotList do
			if Parts.Slots[slot.Id] ~= slot then
				table.insert(problems, `slot {slot.Id} has another slot's id`)
			end
			for _, needed in slot.FitFirst do
				local first = Parts.Slots[needed]
				if first == nil then
					table.insert(problems, `{slot.Id} needs {needed}, which is not a slot`)
				elseif not (first.Level < slot.Level) then
					-- A rebuild fits lower install levels first.
					table.insert(problems, `{slot.Id} needs {needed}, which is not a lower level`)
				end
			end
			local factory = slot.Factory
			local factoryPart = if factory then Parts.Types[factory] else nil
			if factory and (factoryPart == nil or not table.find(factoryPart.Slots, slot.Id)) then
				table.insert(problems, `{slot.Id}'s factory part {factory} does not fit it`)
			end
		end
		for _, partType in Parts.TypeList do
			if Parts.Types[partType.Id] ~= partType then
				table.insert(problems, `part type {partType.Id} has another type's id`)
			end
			if #partType.Slots == 0 then
				table.insert(problems, `{partType.Id} fits no slot`)
			end
			for _, slotId in partType.Slots do
				if Parts.Slots[slotId] == nil then
					table.insert(problems, `{partType.Id} fits {slotId}, which is not a slot`)
				end
			end
		end
		expect(problems).toEqual({})
	end)

	it("knows the things that fit on no car, and keeps them out of the parts", function()
		local ids = {}
		for _, thing in Parts.ThingList do
			table.insert(ids, thing.Id)
			expect(Parts.Types[thing.Id]).toBe(thing)
			expect(table.find(Parts.TypeList, thing)).toBeNil()
			expect(thing.Slots).toEqual({})
			expect(thing.Bolts).toEqual({})
		end

		expect(ids).toEqual({ "jerrycan" })
	end)
end)
