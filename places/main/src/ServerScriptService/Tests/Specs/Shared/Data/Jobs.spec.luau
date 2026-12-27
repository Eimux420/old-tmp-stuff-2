--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")

-- The lowest and highest of some pays.
local function span(pays: { number }): { number }
	return { math.min(table.unpack(pays)), math.max(table.unpack(pays)) }
end

local function payOf(id: string): { number }?
	local job = Jobs.ById[id]
	return job and job.Pay
end

describe("Jobs", function()
	it("pays a crew 50% more for each extra helper, split equally", function()
		-- File 03, section 6.1: a 200 D job for crews of 1 to 4.
		local totals, shares = {}, {}
		for size = 1, 4 do
			local total, each = Jobs.crewPay(200, size)
			table.insert(totals, total)
			table.insert(shares, each)
		end
		expect(totals).toEqual({ 200, 300, 400, 500 })
		expect(shares).toEqual({ 200, 150, 133, 125 })
	end)

	it("lists the 10 jobs, each once", function()
		local ids = {}
		local unfound = {}
		for _, job in Jobs.List do
			table.insert(ids, job.Id)
			if Jobs.ById[job.Id] ~= job then
				table.insert(unfound, job.Id)
			end
		end
		table.sort(ids)
		expect(unfound).toEqual({})
		expect(ids).toEqual({
			"errands",
			"firewood",
			"fishing",
			"logs",
			"mail",
			"neighbours",
			"scrap",
			"snow",
			"starter",
			"towing",
		})
	end)

	it("matches the job table's pay to each job's own pay table", function()
		-- Firewood pays 150 to 250, and the Northpoint order 400.
		local orders, northpoint = {}, {}
		for _, order in Jobs.Firewood.Orders do
			table.insert(if order.IsNorthpoint then northpoint else orders, order.Pay)
		end
		expect(span(orders)).toEqual(payOf("firewood"))
		expect(northpoint).toEqual({ 400 })

		local routes = {}
		for _, route in Jobs.Snow.Routes do
			table.insert(routes, route.Pay)
		end
		expect(span(routes)).toEqual(payOf("snow"))

		expect({ Jobs.Mail.Late, Jobs.Mail.OnTime }).toEqual(payOf("mail"))

		local allLogs = Jobs.Logs.Count * Jobs.Logs.PayEach
		expect({ allLogs, allLogs }).toEqual(payOf("logs"))

		local calls = {}
		for _, call in Jobs.Towing.Calls do
			table.insert(calls, call.Pay)
		end
		expect(span(calls)).toEqual(payOf("towing"))

		local errands = {}
		for _, errand in Jobs.Errands.List do
			table.insert(errands, errand.Pay)
		end
		expect(span(errands)).toEqual(payOf("errands"))

		expect(payOf("scrap")).toBeUndefined()
	end)
end)
