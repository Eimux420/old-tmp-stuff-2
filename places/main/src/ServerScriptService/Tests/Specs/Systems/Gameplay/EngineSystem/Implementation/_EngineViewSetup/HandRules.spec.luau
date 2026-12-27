--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HandRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/HandRules"
)

describe("the right hand of a driver who starts the engine", function()
	it("is on the steering wheel while they do nothing", function()
		expect(HandRules.thingAt(HandRules.newDoing(), 0)).toBeNil()
	end)

	it("is on the knob while the choke moves, and a moment longer", function()
		local doing = HandRules.newDoing()
		doing.ChokeMoved = 10

		expect(HandRules.thingAt(doing, 10)).toBe("choke_knob")
		expect(HandRules.thingAt(doing, 10.3)).toBe("choke_knob")
		expect(HandRules.thingAt(doing, 11)).toBeNil()
	end)

	it("is on the key for as long as the starter turns, and a moment longer", function()
		local doing = HandRules.newDoing()
		doing.KeyTaken, doing.KeyHeld = 10, 14

		expect(HandRules.thingAt(doing, 14)).toBe("key")
		expect(HandRules.thingAt(doing, 14.3)).toBe("key")
		expect(HandRules.thingAt(doing, 15)).toBeNil()
	end)

	it("goes from the knob to the key at once", function()
		local doing = HandRules.newDoing()
		doing.ChokeMoved = 10
		doing.KeyTaken, doing.KeyHeld = 10.1, 10.1

		expect(HandRules.thingAt(doing, 10.1)).toBe("key")
	end)

	it("leaves a key that is held for the knob, and comes back to it", function()
		local doing = HandRules.newDoing()
		doing.KeyTaken, doing.KeyHeld = 10, 12
		doing.ChokeMoved = 12
		expect(HandRules.thingAt(doing, 12)).toBe("choke_knob")

		doing.KeyHeld = 13
		expect(HandRules.thingAt(doing, 13)).toBe("key")
	end)
end)

describe("HandRules.isPull", function()
	it("tells the driver's hand from the choke helper", function()
		expect(HandRules.isPull(50, 75)).toBe(true)
		expect(HandRules.isPull(50, 40)).toBe(true)
		expect(HandRules.isPull(50, 50)).toBe(false)
		-- The helper, as another device hears it
		expect(HandRules.isPull(50, 49)).toBe(false)
		expect(HandRules.isPull(50, 48)).toBe(false)
	end)
end)
