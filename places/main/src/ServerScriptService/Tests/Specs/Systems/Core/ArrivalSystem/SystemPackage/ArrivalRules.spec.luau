--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ArrivalRules = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalRules"
)

-- A stranger's first visit, with some facts changed
local function choose(changes: { [string]: boolean }): ArrivalRules.Place
	local facts: any = {
		IsFarmReady = true,
		HadBody = false,
		WasStoveLit = false,
		IsOwner = true,
		IsVanAtGate = true,
		IsDriverSeatFree = true,
		IsPassengerSeatFree = true,
	}
	for name, value in changes do
		facts[name] = value
	end
	return ArrivalRules.choose(facts)
end

describe("choose", function()
	it("starts a stranger at the wheel of the van", function()
		expect(choose({})).toBe("Driver")
	end)

	it("lets nobody in before their farm is ready", function()
		expect(choose({ IsFarmReady = false })).toBe("Wait")
		expect(choose({ IsFarmReady = false, HadBody = true })).toBe("Wait")
	end)

	it("wakes players up in bed once the stove was lit", function()
		expect(choose({ WasStoveLit = true })).toBe("Bed")
		expect(choose({ WasStoveLit = true, IsOwner = false })).toBe("Bed")
	end)

	it("brings whoever died home, also before the stove was lit", function()
		expect(choose({ HadBody = true })).toBe("Bed")
		expect(choose({ HadBody = true, IsOwner = false })).toBe("Bed")
	end)

	it("puts a guest beside the driver while the van waits at the gate", function()
		expect(choose({ IsOwner = false })).toBe("Passenger")
		expect(choose({ IsOwner = false, IsDriverSeatFree = false })).toBe("Passenger")
	end)

	it("never gives a guest the wheel", function()
		expect(choose({ IsOwner = false, IsPassengerSeatFree = false })).toBe("Gate")
	end)

	it("puts an owner beside a guest who took the wheel", function()
		expect(choose({ IsDriverSeatFree = false })).toBe("Passenger")
		expect(choose({ IsDriverSeatFree = false, IsPassengerSeatFree = false })).toBe("Gate")
	end)

	it("starts at home when the van has left the gate", function()
		expect(choose({ IsVanAtGate = false })).toBe("Bed")
		expect(choose({ IsVanAtGate = false, IsOwner = false })).toBe("Bed")
	end)
end)

describe("pickBed", function()
	it("gives everybody a bed of their own", function()
		expect(ArrivalRules.pickBed({}, "Anna", 4)).toBe(1)
		expect(ArrivalRules.pickBed({ Anna = 1, Ben = 3 }, "Cleo", 4)).toBe(2)
	end)

	it("keeps a player's bed", function()
		expect(ArrivalRules.pickBed({ Anna = 1, Ben = 3 }, "Ben", 4)).toBe(3)
	end)

	it("shares the first bed when all are taken", function()
		expect(ArrivalRules.pickBed({ Anna = 1, Ben = 2 }, "Cleo", 2)).toBe(1)
	end)
end)
