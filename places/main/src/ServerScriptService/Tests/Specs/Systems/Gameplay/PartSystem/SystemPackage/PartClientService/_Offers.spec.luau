--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Offers = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_Offers"
)
const PartWorld = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_PartWorld"
)

const HERE = Vector3.new(4000, 900, 4000)

local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newRoot(): Part
	local root = Instance.new("Part")
	root.Anchored = true
	root.Position = HERE
	root.Parent = workspace
	table.insert(made, root)
	return root
end

local function newCar(slotId: string, isCovered: boolean?): PartWorld.Car
	local point = Instance.new("Attachment")
	point.Name = slotId
	point.Parent = newRoot()
	return {
		Uid = "a.kettu",
		Slots = { point },
		IsFilled = function()
			return false
		end,
		HasBroken = function()
			return false
		end,
		IsHeld = function()
			return false
		end,
		IsCovered = function()
			return isCovered == true
		end,
	}
end

local function newPart(partType: string): PartWorld.CarPart
	local model = Instance.new("Model")
	table.insert(made, model)
	return {
		Uid = "a.1",
		Type = partType,
		Model = model,
		Root = newRoot(),
		At = "hands:1",
		Bolts = "",
		IsBroken = false,
	}
end

local function textFrom(partType: string, car: PartWorld.Car, studs: number): string?
	local from = HERE + Vector3.new(0, 0, studs)
	local offer = Offers.carrying(newPart(partType), { car }, from)
	return if offer then offer.Text else nil
end

describe("Offers.onFoot", function()
	it("says that the part on the car is broken", function()
		local carPart = newPart("battery_std")
		carPart.CarUid, carPart.SlotId, carPart.Bolts = "a.kettu", "battery", "888"
		local function text(): string?
			local offer = Offers.onFoot({ carPart }, { newCar("battery") }, HERE)[1]
			return if offer then offer.Text else nil
		end
		expect(text()).toBe("Work on battery")

		carPart.IsBroken = true
		expect(text()).toBe("Work on broken battery")
	end)
end)

describe("Offers.carrying", function()
	it("fits the battery and the seat a step before the car is in the way", function()
		expect(textFrom("battery_std", newCar("battery"), 6.8)).toBe("Fit battery")
		expect(textFrom("seat_front", newCar("seat_d"), 6.8)).toBe("Fit front seat")
		expect(textFrom("battery_std", newCar("battery"), 7.2)).toBeNil()
	end)

	it("lets the player open the door before the seat goes in", function()
		expect(textFrom("seat_front", newCar("seat_d", true), 6)).toBeNil()
	end)

	it("says what is broken, in the hands and on the car", function()
		local car, old, new = newCar("battery"), newPart("battery_std"), newPart("battery_std")
		old.IsBroken = true
		local function textFor(carPart: PartWorld.CarPart): string?
			local offer = Offers.carrying(carPart, { car }, HERE)
			return if offer then offer.Text else nil
		end
		expect(textFor(old)).toBe("Fit broken battery")

		car.IsFilled = function()
			return true
		end
		expect(textFor(new)).toBe("This spot is taken")

		car.HasBroken = car.IsFilled
		expect(textFor(new)).toBe("Take the old one out first")
		expect(textFor(old)).toBe("This spot is taken")
	end)

	it("counts for a spot where the part goes, against a door beside it", function()
		local offer = Offers.carrying(newPart("seat_front"), { newCar("seat_d") }, HERE)
		expect((offer :: Offers.Offer).Weight).toBeLessThan(0)
	end)
end)
