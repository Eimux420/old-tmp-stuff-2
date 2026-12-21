--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataCheck =
	require("@game/ServerScriptService/Modules/Systems/Core/DevToolsSystem/SystemPackage/DataCheck")
const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

local function realData(): DataCheck.Data
	return {
		Types = Parts.Types,
		Slots = Parts.Slots,
		Remotes = Remotes.List,
		Items = Prices.List,
		Jobs = Jobs.List,
	}
end

describe("DataCheck", function()
	it("writes one line that counts the data", function()
		local ok, line = DataCheck.line(realData())
		expect(ok).toBe(true)
		expect(line).toBe(
			"[Cold Start] Data OK: 55 Kettu parts, 200 bolts, 21 upgrades, 30 remotes, 100 prices, 9 jobs"
		)
	end)

	it("names a slot that needs a slot that does not exist", function()
		local data = realData()
		local slots = table.clone(Parts.Slots)
		local radio = table.clone(slots.radio)
		radio.FitFirst = { "tape_deck" }
		slots.radio = radio
		data.Slots = slots

		local ok, line = DataCheck.line(data)
		expect(ok).toBe(false)
		expect(line).toBe(
			"[Cold Start] Data problem: slot radio needs tape_deck fitted first, but there is no such slot"
		)
	end)

	it("names an item that costs nothing", function()
		local data = realData()
		local items = table.clone(Prices.List)
		local free = table.clone(items[1])
		free.Price = 0
		items[1] = free
		data.Items = items

		local ok, line = DataCheck.line(data)
		expect(ok).toBe(false)
		expect(line).toBe(`[Cold Start] Data problem: {free.Id} costs 0 D`)
	end)
end)
