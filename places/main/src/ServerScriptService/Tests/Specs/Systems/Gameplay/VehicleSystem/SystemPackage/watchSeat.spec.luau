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
	humanoid.SeatPart = now
	seatPartChanged:Fire()
	task.wait()
end

describe("watchSeat", function()
	beforeEach(function()
		seat = Instance.new("Seat")
		otherSeat = Instance.new("Seat")
		seated = Instance.new("BindableEvent")
		seatPartChanged = Instance.new("BindableEvent")
		humanoid = {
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

		seated:Fire(true, nil)
		task.wait()
		change(seat)

		expect(told).toEqual({ seat })
	end)

	it("tells the seat somebody sits in already", function()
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
end)
