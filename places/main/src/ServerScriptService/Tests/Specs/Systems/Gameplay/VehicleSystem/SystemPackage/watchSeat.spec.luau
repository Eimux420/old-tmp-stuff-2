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
local sitChanged: BindableEvent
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

local function setSit(isSitting: boolean)
	humanoid.Sit = isSitting
	sitChanged:Fire()
	task.wait()
end

local function setSeatPart(now: BasePart?)
	humanoid.SeatPart = now
	seatPartChanged:Fire()
	task.wait()
end

local function fireSeated(isSitting: boolean, now: BasePart?)
	seated:Fire(isSitting, now)
	task.wait()
end

local function sitDown(now: BasePart)
	humanoid.Sit = true
	humanoid.SeatPart = now
	sitChanged:Fire()
	seatPartChanged:Fire()
	fireSeated(true, now)
end

describe("watchSeat", function()
	beforeEach(function()
		seat = Instance.new("Seat")
		otherSeat = Instance.new("Seat")
		seated = Instance.new("BindableEvent")
		sitChanged = Instance.new("BindableEvent")
		seatPartChanged = Instance.new("BindableEvent")
		humanoid = {
			Sit = false,
			SeatPart = nil,
			Seated = seated.Event,
			GetPropertyChangedSignal = function(_, property: string)
				return if property == "Sit" then sitChanged.Event else seatPartChanged.Event
			end,
		}
		told = {}
	end)

	afterEach(function()
		for _, item in { seat, otherSeat, seated, sitChanged, seatPartChanged } :: { Instance } do
			item:Destroy()
		end
	end)

	it("tells the seat that comes a frame after the news that somebody sits", function()
		watch()

		setSit(true)
		fireSeated(true, nil)
		setSeatPart(seat)

		expect(told).toEqual({ seat })
	end)

	it("tells the seat that comes a frame before the news that somebody sits", function()
		watch()

		setSeatPart(seat)
		setSit(true)

		expect(told).toEqual({ seat })
	end)

	it("tells the seat somebody sits in already", function()
		humanoid.Sit = true
		humanoid.SeatPart = seat

		watch()

		expect(told).toEqual({ seat })
	end)

	it("tells each change once", function()
		watch()

		sitDown(seat)
		sitDown(seat)
		sitDown(otherSeat)

		expect(told).toEqual({ seat, otherSeat })
	end)

	it("tells nil once the seat lets go of somebody who gets up, and not before", function()
		watch()
		sitDown(seat)

		setSit(false)
		expect(told).toEqual({ seat })
		setSeatPart(nil)
		fireSeated(false, nil)

		expect(told).toEqual({ seat, "none" } :: { any })
	end)

	it("tells nil for somebody who got up while SeatPart stays", function()
		watch()
		sitDown(seat)

		setSit(false)
		fireSeated(false, nil)

		expect(told).toEqual({ seat, "none" } :: { any })
	end)

	it("tells that only once when SeatPart follows later", function()
		watch()
		sitDown(seat)

		setSit(false)
		fireSeated(false, nil)
		setSeatPart(nil)

		expect(told).toEqual({ seat, "none" } :: { any })
	end)

	it("tells nothing when SeatPart names a seat that nobody sits in", function()
		watch()

		setSeatPart(seat)
		setSit(false)

		expect(told).toEqual({})
	end)

	it("tells the same seat again when SeatPart stayed in between", function()
		watch()
		sitDown(seat)

		setSit(false)
		fireSeated(false, nil)
		setSit(true)

		expect(told).toEqual({ seat, "none", seat } :: { any })
	end)

	it("tells no nil on the way from one seat to the next", function()
		watch()
		sitDown(seat)

		-- The events come late, when the humanoid sits in the next seat already.
		humanoid.SeatPart = otherSeat
		sitChanged:Fire()
		fireSeated(false, nil)
		seatPartChanged:Fire()
		fireSeated(true, otherSeat)

		expect(told).toEqual({ seat, otherSeat })
	end)
end)
