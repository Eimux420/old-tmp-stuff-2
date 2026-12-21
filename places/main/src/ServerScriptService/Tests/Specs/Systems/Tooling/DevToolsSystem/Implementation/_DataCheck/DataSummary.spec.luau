--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSummary = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/Implementation/_DataCheck/DataSummary"
)
const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

local function partTypeOf(id: string): Parts.PartType
	local partType = Parts.Types[id]
	assert(partType, `no part type {id}`)
	return table.clone(partType)
end

local function slotOf(id: string): Parts.Slot
	local slot = Parts.Slots[id]
	assert(slot, `no slot {id}`)
	return table.clone(slot)
end

local function itemOf(id: string): Prices.Item
	local item = Prices.Items[id]
	assert(item, `no item {id}`)
	return table.clone(item)
end

local function jobOf(id: string): Jobs.Job
	local job = Jobs.ById[id]
	assert(job, `no job {id}`)
	return job
end

--[[
	A small catalog: the battery and the loom with made-up bolts, two
	upgrades for the battery, two remotes, two items and two jobs.
]]
local function catalog(): DataSummary.Data
	local battery = partTypeOf("battery_std")
	battery.Bolts = { { Count = 2, Size = 10 } }
	local loom = partTypeOf("loom")
	loom.Bolts = { { Count = 3, Size = 8 } }
	local heavyBattery = partTypeOf("battery_hd")
	local secondHeavyBattery = partTypeOf("battery_hd")
	secondHeavyBattery.Id = "battery_hd_2"
	return {
		Types = { battery, loom, heavyBattery, secondHeavyBattery },
		Slots = { slotOf("battery"), slotOf("loom") },
		Remotes = {
			{ Name = "Fit", IsFromClient = true, IsUnreliable = false, PerSecond = 2, Args = {} },
			{ Name = "News", IsFromClient = false, IsUnreliable = false, Args = {} },
		},
		Items = { itemOf("tyre_winter"), itemOf("kit_engine") },
		Jobs = { jobOf("starter"), jobOf("firewood") },
	}
end

describe("DataSummary", function()
	it("writes one line that counts the data", function()
		local isSound, line = DataSummary.summarize(catalog())

		expect(isSound).toBe(true)
		expect(line).toBe(
			"[Cold Start] Data OK: 2 Kettu parts, 5 bolts, 2 upgrades, 2 remotes, 2 prices, 2 jobs"
		)
	end)

	it("names a slot that needs a slot that does not exist", function()
		local data = catalog()
		data.Slots[1].FitFirst = { "tape_deck" }

		local isSound, line = DataSummary.summarize(data)

		expect(isSound).toBe(false)
		expect(line).toBe(
			"[Cold Start] Data problem: slot battery needs tape_deck fitted first, which is not a slot"
		)
	end)

	it("names an item that costs nothing", function()
		local data = catalog()
		data.Items[1].Price = 0

		local isSound, line = DataSummary.summarize(data)

		expect(isSound).toBe(false)
		expect(line).toBe("[Cold Start] Data problem: tyre_winter costs 0 D")
	end)

	it("finds the game's own data sound", function()
		local isSound = DataSummary.summarize({
			Types = Parts.TypeList,
			Slots = Parts.SlotList,
			Remotes = Remotes.List,
			Items = Prices.List,
			Jobs = Jobs.List,
		})

		expect(isSound).toBe(true)
	end)
end)
