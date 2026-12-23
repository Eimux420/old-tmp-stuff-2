--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)
const pickSeat =
	require("@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/Implementation/pickSeat")

local function nameOf(seat: Seat?): string?
	return if seat then seat.Name else nil
end

-- Specs can't sit down in a seat, so a taken one is taken out.
local function take(van: Model): string?
	local seat = pickSeat(van, false)
	local name = nameOf(seat)
	if seat then
		seat:Destroy()
	end
	return name
end

describe("The seats of the van for who arrives", function()
	it("gives the driver the wheel, and nothing else", function()
		local van = buildStandInValko()
		local wheel = pickSeat(van, true)
		expect(nameOf(wheel)).toBe("DriverSeat")
		if wheel then
			wheel:Destroy()
		end
		expect(pickSeat(van, true)).toBeNil()
		van:Destroy()
	end)

	it("puts guests in front as long as there is room, and never at the wheel", function()
		local van = buildStandInValko()
		expect(take(van)).toBe("PassengerSeat")
		expect(take(van)).toBe("MiddleSeat")
		expect(take(van)).toBe("CargoSeat")
		expect(take(van)).toBeNil()
		van:Destroy()
	end)
end)
