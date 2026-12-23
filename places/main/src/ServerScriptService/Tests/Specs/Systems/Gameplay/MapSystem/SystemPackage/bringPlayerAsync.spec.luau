--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)

const FAR, NEAR = CFrame.new(5000, 20, 0), CFrame.new(40, 5, 0)
-- Longer than somebody takes to leave a seat.
const A_WHILE = 0.6
-- Longer than a player gets before they are cut loose.
const TOO_LONG = 1.5

-- The calls that wait until the device has loaded their place.
local loading: { [Vector3]: thread? } = {}
-- Where the player was put, in order.
local places: { CFrame } = {}
local humanoid: { SeatPart: {}?, Sit: boolean }

beforeEach(function()
	loading = {}
	places = {}
	humanoid = { SeatPart = nil, Sit = false }
end)

-- A seat that holds somebody and never lets go of them by itself, and its weld.
local function newSeat(occupant: {}): ({}, Weld)
	const folder = Instance.new("Folder")
	const weld = Instance.new("Weld")
	weld.Name = "SeatWeld"
	weld.Parent = folder
	const seat = {
		Occupant = occupant,
		FindFirstChild = function(_self: any, name: string): Instance?
			return folder:FindFirstChild(name)
		end,
	}
	return seat, weld
end

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(): Player
	return {
		RequestStreamAroundAsync = function(_self: any, position: Vector3)
			loading[position] = coroutine.running()
			coroutine.yield()
		end,
		Character = {
			FindFirstChildOfClass = function(): any
				return humanoid
			end,
			PivotTo = function(_self: any, place: CFrame)
				table.insert(places, place)
			end,
		},
	} :: any
end

-- Answers with what the call has answered so far.
local function bring(player: Player, place: CFrame): () -> boolean?
	local answer: boolean? = nil
	task.spawn(function()
		answer = bringPlayerAsync(player, place)
	end)
	return function()
		return answer
	end
end

local function finishLoading(place: CFrame)
	task.spawn(assert(loading[place.Position], "nobody waits for this place"))
end

describe("bringPlayerAsync", function()
	it("puts a player at a place once their device has it", function()
		local player = newPlayer()

		local answer = bring(player, FAR)
		expect(places).toEqual({})
		finishLoading(FAR)

		expect(places).toEqual({ FAR })
		expect(answer()).toBe(true)
	end)

	it("lets the newer of two calls win, also when the older one waits longer", function()
		local player = newPlayer()

		local older = bring(player, FAR)
		local newer = bring(player, NEAR)
		finishLoading(NEAR)
		finishLoading(FAR)

		expect(places).toEqual({ NEAR })
		expect(older()).toBe(false)
		expect(newer()).toBe(true)
	end)

	it("lets the newer one win when the player is just leaving a seat", function()
		local player = newPlayer()
		humanoid.SeatPart = {}

		local older = bring(player, FAR)
		finishLoading(FAR)
		humanoid.SeatPart = nil
		local newer = bring(player, NEAR)
		finishLoading(NEAR)
		-- Their device still puts them beside the seat.
		expect(places).toEqual({})
		task.wait(A_WHILE)

		expect(places).toEqual({ NEAR })
		expect(older()).toBe(false)
		expect(newer()).toBe(true)
	end)

	it("cuts a player loose who stays in their seat", function()
		local seat, weld = newSeat(humanoid)
		humanoid.SeatPart = seat

		bring(newPlayer(), FAR)
		finishLoading(FAR)
		task.wait(TOO_LONG)

		expect(weld.Parent).toBeNil()
		expect(places).toEqual({ FAR })
	end)

	it("leaves another player in the seat that somebody left before", function()
		local seat, weld = newSeat({})
		humanoid.SeatPart = seat

		bring(newPlayer(), FAR)
		finishLoading(FAR)
		task.wait(TOO_LONG)

		expect(weld.Parent).never.toBeNil()
		expect(places).toEqual({ FAR })
	end)

	it("counts for each player alone", function()
		local one, other = newPlayer(), newPlayer()

		bring(one, FAR)
		bring(other, NEAR)
		finishLoading(NEAR)
		finishLoading(FAR)

		expect(places).toEqual({ NEAR, FAR })
	end)
end)
