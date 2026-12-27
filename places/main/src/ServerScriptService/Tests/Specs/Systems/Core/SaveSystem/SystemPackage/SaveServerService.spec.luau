--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const IdsDrawer =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/IdsDrawer")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))
type Stove = { logs: number }
type Money = { cash: number }

-- Two made-up systems, each with a drawer.
const STOVE: SaveTypes.Drawer<Stove> = {
	Record = "Farm",
	Name = "stove",
	Blank = function()
		return { logs = 10 }
	end,
	Problem = function(stove: Stove)
		return if stove.logs < 0 then `the stove has {stove.logs} logs` else nil
	end,
}
const MONEY: SaveTypes.Drawer<Money> = {
	Record = "Player",
	Name = "money",
	Blank = function()
		return { cash = 300 }
	end,
	Problem = function()
		return nil
	end,
}

const ANNA_FARM = "a"
const BEN_FARM = "b"

local cloud: FakeCloud.FakeCloud
local service: Service
-- What the players read when they were sent out.
local kicks: { string }

local function newPlayer(userId: number): Player
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = function(_player: any, message: string)
			table.insert(kicks, message)
		end,
	} :: any
end

-- A server of its own on the same cloud.
local function startServer(): Service
	-- The service remembers its farms.
	jest.resetModules()
	local newService = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	newService:Use(cloud:AddServer().Store, { Current = 1, Steps = {}, Drawers = { IdsDrawer } })
	newService:AddDrawer(STOVE)
	newService:AddDrawer(MONEY)
	return newService
end

describe("SaveServerService", function()
	local anna: Player
	local ben: Player

	beforeEach(function()
		cloud = FakeCloud.new()
		kicks = {}
		service = startServer()
		anna = newPlayer(10)
		ben = newPlayer(11)
	end)

	it("opens a record for a player and one for their farm", function()
		service:OpenAsync(anna)

		expect(service:PlayerDrawer(anna, MONEY)).toEqual({ cash = 300 })
		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 10 })
	end)

	it("keeps the farms of two players apart", function()
		service:OpenAsync(anna)
		service:OpenAsync(ben)

		local stove = service:FarmDrawer(ANNA_FARM, STOVE)
		if stove then
			stove.logs = 3
		end

		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 3 })
		expect(service:FarmDrawer(BEN_FARM, STOVE)).toEqual({ logs = 10 })
	end)

	it("tells the other systems when a farm opens, with its drawers ready", function()
		local heard: { any } = {}
		service.FarmOpened:Connect(function(farmId, owner)
			table.insert(heard, {
				Farm = farmId,
				Owner = owner.UserId,
				Stove = service:FarmDrawer(farmId, STOVE),
			})
		end)

		service:OpenAsync(anna)

		expect(heard).toEqual({ { Farm = ANNA_FARM, Owner = 10, Stove = { logs = 10 } } })
	end)

	it("lets a system put its last touch to a farm that closes", function()
		service.FarmSaving:Connect(function(farmId)
			local stove = service:FarmDrawer(farmId, STOVE)
			if stove then
				stove.logs = 7
			end
		end)
		service:OpenAsync(anna)
		service:Close(anna)

		local nextServer = startServer()
		nextServer:OpenAsync(anna)

		expect(nextServer:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 7 })
	end)

	it("takes a farm away when its player leaves, and leaves the others", function()
		local closed: { string } = {}
		service.FarmClosed:Connect(function(farmId)
			table.insert(closed, farmId)
		end)
		service:OpenAsync(anna)
		service:OpenAsync(ben)

		service:Close(anna)

		expect(closed).toEqual({ ANNA_FARM })
		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toBeNil()
		expect(service:PlayerDrawer(anna, MONEY)).toBeNil()
		expect(service:FarmDrawer(BEN_FARM, STOVE)).toEqual({ logs = 10 })
	end)

	it("gives the farm back to a player who comes again", function()
		service:OpenAsync(anna)
		local stove = service:FarmDrawer(ANNA_FARM, STOVE)
		if stove then
			stove.logs = 2
		end
		service:Close(anna)

		service:OpenAsync(newPlayer(10))

		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 2 })
	end)

	it("does not close a farm for somebody who has just come back to it", function()
		service:OpenAsync(anna)
		service:Close(anna)
		service:OpenAsync(newPlayer(10))

		service:Close(anna)

		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 10 })
	end)

	describe("that lets a farm stay after its owner has gone", function()
		local heard: { string }

		beforeEach(function()
			heard = {}
			jest.useFakeTimers()
			service:SetStay(120)
			service.FarmOpened:Connect(function(farmId)
				table.insert(heard, `open {farmId}`)
			end)
			service.FarmLeft:Connect(function(farmId, owner)
				table.insert(heard, `left {farmId} {owner.Name}`)
			end)
			service.FarmClosed:Connect(function(farmId)
				table.insert(heard, `closed {farmId}`)
			end)
			service:OpenAsync(anna)
		end)

		afterEach(function()
			jest.useRealTimers()
		end)

		local function setLogs(logs: number)
			local stove = service:FarmDrawer(ANNA_FARM, STOVE)
			if stove then
				stove.logs = logs
			end
		end

		it("closes it when the time is over", function()
			service:Close(anna)

			expect(service:HasLeft(ANNA_FARM)).toBe(true)
			expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 10 })
			expect(service:PlayerDrawer(anna, MONEY)).toBeNil()
			jest.advanceTimersByTime(119_000)
			expect(heard).toEqual({ "open a", "left a Player10" })

			jest.advanceTimersByTime(2_000)
			expect(heard).toEqual({ "open a", "left a Player10", "closed a" })
			expect(service:HasLeft(ANNA_FARM)).toBe(false)
			expect(service:FarmDrawer(ANNA_FARM, STOVE)).toBeNil()
		end)

		it("closes one at once that is not worth staying for", function()
			setLogs(4)
			service:SkipStay(ANNA_FARM)
			expect(heard).toEqual({ "open a" })

			service:Close(anna)

			expect(heard).toEqual({ "open a", "closed a" })
			local again = newPlayer(10)
			service:OpenAsync(again)
			expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 4 })
			-- The next time it stays again.
			service:Close(again)
			expect(service:HasLeft(ANNA_FARM)).toBe(true)

			service:SkipStay(ANNA_FARM)

			expect(service:HasLeft(ANNA_FARM)).toBe(false)
			jest.advanceTimersByTime(300_000)
			expect(#heard).toBe(5)
		end)

		it("saves it at once, and nothing that happens to it afterwards", function()
			setLogs(4)
			service:Close(anna)
			setLogs(1)

			local nextServer = startServer()
			nextServer:OpenAsync(newPlayer(10))

			expect(nextServer:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 4 })
			expect(kicks).toEqual({})
		end)

		it("closes it before it opens again for an owner who is back", function()
			setLogs(4)
			service:Close(anna)
			setLogs(1)
			local again = newPlayer(10)

			service:OpenAsync(again)
			service:Close(anna)

			expect(heard).toEqual({ "open a", "left a Player10", "closed a", "open a" })
			expect(service:FarmDrawer(ANNA_FARM, STOVE)).toEqual({ logs = 4 })
			expect(service:HasLeft(ANNA_FARM)).toBe(false)
			-- And the old end of the time is forgotten.
			jest.advanceTimersByTime(300_000)
			expect(#heard).toBe(4)
		end)

		it("lets it stay when the save of an owner who is back does not open", function()
			service:Close(anna)
			cloud.Failures = 1

			service:OpenAsync(newPlayer(10))

			expect(#kicks).toBe(1)
			expect(service:HasLeft(ANNA_FARM)).toBe(true)
			jest.advanceTimersByTime(121_000)
			expect(heard).toEqual({ "open a", "left a Player10", "closed a" })
		end)

		it("closes it at once when another server has taken it over", function()
			startServer():OpenAsync(newPlayer(10))

			expect(heard).toEqual({ "open a", "closed a" })
		end)
	end)

	it("opens a farm once for one visit", function()
		local openings = 0
		service.FarmOpened:Connect(function()
			openings += 1
		end)

		service:OpenAsync(anna)
		service:OpenAsync(anna)

		expect(openings).toBe(1)
		expect(kicks).toEqual({})
	end)

	it("turns down a question for the drawer of another record", function()
		service:OpenAsync(anna)

		expect(function()
			service:FarmDrawer(ANNA_FARM, MONEY)
		end).toThrow("money")
		expect(function()
			service:PlayerDrawer(anna, STOVE)
		end).toThrow("stove")
	end)

	it("sends a player out whose save does not open, and opens no farm", function()
		cloud.Failures = 1

		service:OpenAsync(anna)

		expect(kicks).toEqual({ "Your save could not load, please rejoin." })
		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toBeNil()
	end)

	it("sends a player out whose farm was opened on another server", function()
		local closed: { string } = {}
		service.FarmClosed:Connect(function(farmId)
			table.insert(closed, farmId)
		end)
		service:OpenAsync(anna)

		startServer():OpenAsync(newPlayer(10))

		expect(#kicks).toBe(1)
		expect(closed).toEqual({ ANNA_FARM })
		expect(service:FarmDrawer(ANNA_FARM, STOVE)).toBeNil()
	end)

	it("says when a player's farm can't be saved, and when it can again", function()
		local isOn = true
		service:SetSwitch(function()
			return isOn
		end)
		local heard: { { Who: Player, IsInTrouble: boolean } } = {}
		service.SavingFailed:Connect(function(player: Player, isInTrouble: boolean)
			table.insert(heard, { Who = player, IsInTrouble = isInTrouble })
		end)
		service:OpenAsync(anna)
		service:OpenAsync(ben)
		local stored = cloud.Texts.User_1

		isOn = false
		service:Close(ben)
		service:Close(anna)

		expect(#heard).toBe(2)
		expect(heard[1].Who).toBe(ben)
		expect(heard[2].Who).toBe(anna)
		expect(heard[1].IsInTrouble and heard[2].IsInTrouble).toBe(true)
		expect(cloud.Texts.User_1).toBe(stored)
	end)

	it("says at once that nothing is saved to a player who comes while it is off", function()
		service:SetSwitch(function()
			return false
		end)
		local heard: { Player } = {}
		service.SavingFailed:Connect(function(player: Player, isInTrouble: boolean)
			if isInTrouble then
				table.insert(heard, player)
			end
		end)

		service:OpenAsync(anna)

		expect(#heard).toBe(1)
		expect(heard[1]).toBe(anna)
	end)

	describe("NewId", function()
		it("gives every thing an id nobody else has", function()
			service:OpenAsync(anna)
			service:OpenAsync(ben)

			expect(service:NewId(ANNA_FARM)).toBe("a.1")
			expect(service:NewId(ANNA_FARM)).toBe("a.2")
			expect(service:NewId(BEN_FARM)).toBe("b.1")
		end)

		it("counts on after the farm was closed", function()
			service:OpenAsync(anna)
			service:NewId(ANNA_FARM)
			service:Close(anna)

			local nextServer = startServer()
			nextServer:OpenAsync(anna)

			expect(nextServer:NewId(ANNA_FARM)).toBe("a.2")
		end)

		it("gives none for a farm that is not open", function()
			expect(function()
				service:NewId(ANNA_FARM)
			end).toThrow("not open")
		end)
	end)

	describe("AddDrawer", function()
		it("turns down a second drawer with the same name", function()
			expect(function()
				service:AddDrawer(STOVE)
			end).toThrow("stove")
		end)

		it("turns down a drawer that comes after the first farm", function()
			service:OpenAsync(anna)

			local late = table.clone(STOVE)
			late.Name = "late"

			expect(function()
				service:AddDrawer(late)
			end).toThrow("late")
		end)
	end)
end)
