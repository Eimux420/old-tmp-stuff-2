--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

-- File 01, section 3, the "Used D" column: Bengt's price at 40% and at 85%
-- condition.
const USED: { [string]: { number } } = {
	block_1300 = { 440, 585 },
	pistons_1300 = { 205, 270 },
	cam_stock = { 110, 140 },
	oilpump = { 70, 90 },
	oilpan = { 45, 60 },
	head_1300 = { 235, 310 },
	valvecover = { 30, 40 },
	carb_single = { 125, 170 },
	exmani_stock = { 75, 95 },
	exhaust_stock = { 95, 125 },
	dist_stock = { 80, 105 },
	clutch_stock = { 125, 170 },
	gearbox_4 = { 255, 335 },
	driveshaft = { 105, 135 },
	axle_rear = { 345, 455 },
	fuelpump = { 55, 70 },
	fuellines = { 35, 45 },
	tank_40 = { 95, 125 },
	waterpump = { 75, 95 },
	thermostat = { 15, 25 },
	radiator = { 120, 155 },
	heater = { 90, 115 },
	battery_std = { 60, 80 },
	loom = { 145, 195 },
	starter = { 95, 125 },
	alternator = { 110, 140 },
	headlights = { 70, 90 },
	rearlights = { 45, 60 },
	wipers = { 60, 80 },
	master_cyl = { 85, 110 },
	brakes_rear = { 90, 115 },
	handbrake = { 40, 50 },
	corner_front = { 135, 180 },
	shocks_rear = { 80, 105 },
	rack = { 165, 220 },
	wheel_steer = { 35, 45 },
	bonnet_steel = { 90, 115 },
	door = { 120, 155 },
	bumper_front = { 75, 95 },
	bumper_rear = { 55, 70 },
	windscreen = { 100, 130 },
	seat_front = { 80, 105 },
	seat_rear = { 60, 80 },
	dash = { 125, 160 },
	radio = { 45, 60 },
	wheel_steel = { 70, 90 },
}

local function itemOf(id: string): Prices.Item
	local item = Prices.Items[id]
	assert(item, `no item {id}`)
	return item
end

describe("Prices", function()
	it("gives Bengt's used price range of file 01 for every part he sells used", function()
		local ranges: { [string]: { number } } = {}
		for _, partType in Parts.TypeList do
			if not partType.IsUpgrade and not partType.IsNewOnly then
				local price = partType.Price :: number
				ranges[partType.Id] = { Prices.usedPrice(price, 40), Prices.usedPrice(price, 85) }
			end
		end
		expect(ranges).toEqual(USED)
	end)

	it("keeps head gaskets, spark plugs and brake lines new only", function()
		local newOnly = {}
		for _, partType in Parts.TypeList do
			if partType.IsNewOnly then
				table.insert(newOnly, partType.Id)
			end
		end
		table.sort(newOnly)
		expect(newOnly).toEqual({ "brakelines", "headgasket", "plugs" })
	end)

	it("sells a used winter tyre for 35 to 50 D", function()
		local tyre = itemOf("tyre_winter").Price
		expect({ Prices.usedPrice(tyre, 40), Prices.usedPrice(tyre, 85) }).toEqual({ 35, 50 })
	end)

	it("gives every item its own id, never a part type's", function()
		local seen: { [string]: boolean } = {}
		local clashes = {}
		for _, item in Prices.List do
			if seen[item.Id] or Prices.Items[item.Id] ~= item or Parts.Types[item.Id] then
				table.insert(clashes, item.Id)
			end
			seen[item.Id] = true
		end
		expect(clashes).toEqual({})
	end)

	it("prices every item above zero, sold by someone known", function()
		local known: { [string]: boolean? } = {}
		for _, seller in Prices.Sellers do
			known[seller] = true
		end
		local wrong = {}
		for _, item in Prices.List do
			if not (item.Price > 0) then
				table.insert(wrong, `{item.Id} costs {item.Price} D`)
			end
			if #item.Sellers == 0 then
				table.insert(wrong, `{item.Id} has no seller`)
			end
			for _, seller in item.Sellers do
				if not known[seller] then
					table.insert(wrong, `{item.Id} is sold by {seller}`)
				end
			end
		end
		-- A part type may have no seller: a race prize, say.
		for _, partType in Parts.TypeList do
			for _, seller in partType.Sellers do
				if not known[seller] then
					table.insert(wrong, `{partType.Id} is sold by {seller}`)
				end
			end
		end
		expect(wrong).toEqual({})
	end)

	it("sells a rebuild kit for every kit a part type names", function()
		local missing = {}
		for _, partType in Parts.TypeList do
			local kit = partType.Kit
			if kit and Prices.Items[`kit_{string.lower(kit)}`] == nil then
				table.insert(missing, partType.Id)
			end
		end
		expect(missing).toEqual({})
	end)

	it("costs about 6,300 D for every farm upgrade", function()
		local total = 0
		for _, item in Prices.List do
			if item.Kind == "FarmUpgrade" then
				total += item.Price * (item.Most or 1)
			end
		end
		expect(math.floor(total / 100 + 0.5) * 100).toBe(6300)
	end)
end)
