--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

type Totals = {
	parts: number,
	bolts: number,
	good: number,
	broken: number,
	missing: number,
	new: number,
	cheap: number,
}

-- File 01, section 3, "Totals by group", one row per group like the design table.
-- stylua: ignore
const TOTALS: { [string]: Totals } = {
	Engine = { parts = 13, bolts = 56, good = 5, broken = 4, missing = 4, new = 1405, cheap = 820 },
	Drivetrain = { parts = 4, bolts = 20, good = 1, broken = 1, missing = 2, new = 990, cheap = 295 },
	Fuel = { parts = 3, bolts = 10, good = 0, broken = 1, missing = 2, new = 370, cheap = 235 },
	Cooling = { parts = 4, bolts = 16, good = 1, broken = 1, missing = 2, new = 425, cheap = 265 },
	Electrics = { parts = 7, bolts = 17, good = 1, broken = 2, missing = 4, new = 880, cheap = 460 },
	Brakes = { parts = 4, bolts = 15, good = 1, broken = 1, missing = 2, new = 360, cheap = 265 },
	Suspension = { parts = 5, bolts = 19, good = 2, broken = 1, missing = 2, new = 510, cheap = 275 },
	Body = { parts = 6, bolts = 17, good = 1, broken = 1, missing = 4, new = 880, cheap = 555 },
	Interior = { parts = 5, bolts = 14, good = 2, broken = 0, missing = 3, new = 370, cheap = 175 },
	Wheels = { parts = 4, bolts = 16, good = 4, broken = 0, missing = 0, new = 300, cheap = 180 },
}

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
	for _, id in Parts.SlotOrder do
		local slot = Parts.Slots[id]
		if slot.Number then
			table.insert(slots, slot)
		end
	end
	return slots
end

local function factoryType(slot: Parts.Slot): Parts.PartType
	return Parts.Types[slot.Factory :: string]
end

-- The cheap path's rules, under file 01's totals table.
local function cheapPrice(partType: Parts.PartType): number
	for _, find in partType.Finds do
		if find == "FactoryFixed" or find == "NorthpointFixed" then
			return 0
		end
	end
	local price = partType.Price :: number
	if partType.NewOnly or partType.Id == "battery_std" then
		return price
	end
	return Prices.usedPrice(price, 80)
end

describe("Parts", function()
	it("has the Kettu's 55 slots, numbered 1 to 55, and 9 slots that upgrades bring", function()
		local numbers: { [number]: boolean } = {}
		local upgradeSlots = 0
		for _, id in Parts.SlotOrder do
			local slot = Parts.Slots[id]
			local number = slot.Number
			if number then
				expect(numbers[number]).toBeUndefined()
				numbers[number] = true
			else
				upgradeSlots += 1
				expect(slot.Factory).toBeUndefined()
			end
		end
		for number = 1, 55 do
			expect(numbers[number]).toBe(true)
		end
		expect(#kettuSlots()).toBe(55)
		expect(upgradeSlots).toBe(9)
	end)

	it("has 49 part types for the Kettu's slots and 21 upgrades", function()
		local factoryTypes: { [string]: boolean } = {}
		local typeCount = 0
		for _, slot in kettuSlots() do
			local id = slot.Factory :: string
			if not factoryTypes[id] then
				factoryTypes[id] = true
				typeCount += 1
			end
		end
		local upgrades = 0
		for _, partType in Parts.Types do
			if partType.Upgrade then
				upgrades += 1
				expect(factoryTypes[partType.Id]).toBeUndefined()
			end
		end
		expect(typeCount).toBe(49)
		expect(upgrades).toBe(21)
	end)

	it("matches file 01's totals for every group", function()
		local found: { [string]: Totals } = {}
		for _, slot in kettuSlots() do
			local totals = found[slot.Group]
			if totals == nil then
				totals =
					{ parts = 0, bolts = 0, good = 0, broken = 0, missing = 0, new = 0, cheap = 0 }
				found[slot.Group] = totals
			end
			local partType = factoryType(slot)
			local barn = slot.Barn :: Parts.Barn
			totals.parts += 1
			totals.bolts += boltCount(partType)
			if barn.State == "Good" then
				totals.good += 1
			else
				if barn.State == "Broken" then
					totals.broken += 1
				else
					totals.missing += 1
				end
				totals.new += partType.Price :: number
				totals.cheap += cheapPrice(partType)
			end
		end
		-- The wheels are good, but they need 4 winter tyres.
		local tyre = Prices.Items.tyre_winter.Price
		found.Wheels.new += 4 * tyre
		found.Wheels.cheap += 4 * Prices.usedPrice(tyre, 80)

		expect(found).toEqual(TOTALS)
	end)

	it("costs 6,490 D to get every part new and 3,525 D on the cheap path", function()
		local new, cheap = 0, 0
		for _, totals in TOTALS do
			new += totals.new
			cheap += totals.cheap
		end
		expect(new).toBe(6490)
		expect(cheap).toBe(3525)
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
		local plugged: { [string]: boolean } = {}
		local count = 0
		for _, slot in kettuSlots() do
			local partType = factoryType(slot)
			if partType.Plug and not plugged[partType.Id] then
				plugged[partType.Id] = true
				count += 1
			end
		end
		expect(count).toBe(9)
		expect(Parts.Types.loom.Sockets).toBe(9)
	end)

	it("names only slots and part types that exist, in an order a rebuild can follow", function()
		for id, slot in Parts.Slots do
			expect(slot.Id).toBe(id)
			for _, needed in slot.FitFirst do
				expect(needed).never.toBe(id)
				local first = Parts.Slots[needed]
				expect(first).toBeDefined()
				-- A rebuild fits lower install levels first.
				expect(first.Level < slot.Level).toBe(true)
			end
			local factory = slot.Factory
			if factory then
				expect(table.find(Parts.Types[factory].Slots, id)).toBeDefined()
			end
		end
		for id, partType in Parts.Types do
			expect(partType.Id).toBe(id)
			expect(#partType.Slots > 0).toBe(true)
			for _, slotId in partType.Slots do
				expect(Parts.Slots[slotId]).toBeDefined()
			end
		end
		expect(#Parts.SlotOrder).toBe(64)
	end)
end)
