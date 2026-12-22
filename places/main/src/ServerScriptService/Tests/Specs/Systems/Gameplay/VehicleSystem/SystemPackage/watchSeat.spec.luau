--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const watchSeat = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/watchSeat"
)

local seat: Seat
local otherSeat: Seat
local seated: BindableEvent
local seatPartChanged: BindableEvent
-- Stands in for a Humanoid, because nobody can sit down while no game runs
local humanoid: {
	Sit: boolean,
	SeatPart: BasePart?,
	Seated: RBXScriptSignal,
	GetPropertyChangedSignal: (self: any, property: string) -> RBXScriptSignal,
}
-- "none" stands for nobody in a seat
local told: { BasePart | "none" }

local function watch()
	watchSeat((humanoid :: any) :: Humanoid, function(now: BasePart?)
		table.insert(told, now or "none")
	end)
end

local function change(now: BasePart?)
	humanoid.Sit = now ~= nil
	humanoid.SeatPart = now
	seatPartChanged:Fire()
	task.wait()
end

local function sit(isSeated: boolean, now: BasePart?)
	humanoid.Sit = isSeated
	seated:Fire(isSeated, now)
	task.wait()
end

describe("watchSeat", function()
	beforeEach(function()
		seat = Instance.new("Seat")
		otherSeat = Instance.new("Seat")
		seated = Instance.new("BindableEvent")
		seatPartChanged = Instance.new("BindableEvent")
		humanoid = {
			Sit = false,
			SeatPart = nil,
			Seated = seated.Event,
			GetPropertyChangedSignal = function()
				return seatPartChanged.Event
			end,
		}
		told = {}
	end)

	afterEach(function()
		for _, item in { seat, otherSeat, seated, seatPartChanged } :: { Instance } do
			item:Destroy()
		end
	end)

	it("tells the seat that comes a frame after the news that somebody sits", function()
		watch()

		sit(true, nil)
		change(seat)

		expect(told).toEqual({ seat })
	end)

	it("tells the seat somebody sits in already", function()
		humanoid.Sit = true
		humanoid.SeatPart = seat

		watch()

		expect(told).toEqual({ seat })
	end)

	it("tells each change once, and nil for getting up", function()
		watch()

		change(seat)
		change(seat)
		change(otherSeat)
		change(nil)

		expect(told).toEqual({ seat, otherSeat, "none" } :: { any })
	end)

	it("tells nil for somebody who got up while SeatPart stays", function()
		watch()
		change(seat)

		sit(false, nil)

		expect(told).toEqual({ seat, "none" } :: { any })
	end)

	it("tells that only once when SeatPart follows later", function()
		watch()
		change(seat)

		sit(false, nil)
		change(nil)

		expect(told).toEqual({ seat, "none" } :: { any })
	end)

	it("tells nothing when SeatPart names a seat that nobody sits in", function()
		watch()

		humanoid.SeatPart = seat
		seatPartChanged:Fire()
		task.wait()

		expect(told).toEqual({})
	end)

	it("tells the same seat again when SeatPart stayed in between", function()
		watch()
		change(seat)

		sit(false, nil)
		sit(true, seat)

		expect(told).toEqual({ seat, "none", seat } :: { any })
	end)

	it("tells no nil on the way from one seat to the next", function()
		watch()
		change(seat)

		-- The events come late, when the humanoid sits in the next seat already.
		humanoid.SeatPart = otherSeat
		seated:Fire(false, nil)
		seatPartChanged:Fire()
		seated:Fire(true, otherSeat)
		task.wait()

		expect(told).toEqual({ seat, otherSeat })
	end)
end)
