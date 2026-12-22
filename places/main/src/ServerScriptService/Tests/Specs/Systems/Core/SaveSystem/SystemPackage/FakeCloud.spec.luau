--!strict

const HttpService = game:GetService("HttpService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const KEY = "User_1"

-- Holds a save with nothing in it but its cash.
type Player = {
	Cash: number,
	WhenPacked: (() -> ())?,
	IsLost: boolean,
	IsOver: boolean,
	Session: SaveTypes.Session?,
	Raw: SaveTypes.RawSave?,
}

local function claim(server: FakeCloud.FakeServer, cash: number, hasLeft: boolean?): Player
	local player: Player = { Cash = cash, IsLost = false, IsOver = false }
	player.Session, player.Raw = server.Store.Claim(KEY, {
		IsWanted = function()
			return not hasLeft
		end,
		Pack = function()
			if player.WhenPacked then
				player.WhenPacked()
			end
			return { cash = player.Cash }
		end,
		Lost = function()
			player.IsLost = true
		end,
		Over = function()
			player.IsOver = true
		end,
	})
	return player
end

local function sessionOf(player: Player): SaveTypes.Session
	return player.Session :: SaveTypes.Session
end

describe("FakeCloud", function()
	local cloud: FakeCloud.FakeCloud
	local server: FakeCloud.FakeServer
	local otherServer: FakeCloud.FakeServer

	beforeEach(function()
		cloud = FakeCloud.new()
		server = cloud:AddServer()
		otherServer = cloud:AddServer()
	end)

	afterEach(function()
		-- Ends the last writes that are still being tried.
		cloud.Failures = 0
	end)

	it("gives a new player an empty save, and later what was written", function()
		local first = claim(server, 300)
		expect(first.Raw).toEqual({})
		sessionOf(first).Release()
		expect(first.IsOver).toBe(true)

		expect(claim(otherServer, 0).Raw).toEqual({ cash = 300 })
	end)

	it("fails as many calls as it is told to", function()
		cloud.Failures = 1

		expect(claim(server, 300).Session).toBeNil()
		expect(claim(server, 300).Session).never.toBeNil()
	end)

	it("lets the first server write a last time when another one claims the save", function()
		local first = claim(server, 300)
		first.Cash = 450

		local second = claim(otherServer, 0)

		expect(second.Raw).toEqual({ cash = 450 })
		expect(first.IsLost).toBe(true)
		-- What the first one does from now on reaches nobody.
		first.Cash = 9999
		sessionOf(first).Write()
		sessionOf(first).Release()
		expect(cloud.Texts[KEY]).toBe('{"cash":450}')
	end)

	it("gives a crashed server's save as it was last written", function()
		local first = claim(server, 300)
		sessionOf(first).Write()
		first.Cash = 450
		server.Crash()

		expect(claim(otherServer, 0).Raw).toEqual({ cash = 300 })
		expect(first.IsLost).toBe(false)
	end)

	it("waits for the last write of the server that has the save", function()
		local first = claim(server, 300)
		-- The cloud answers the claim below, and then fails twice.
		first.WhenPacked = function()
			cloud.Failures = 2
		end

		expect(claim(otherServer, 0).Raw).toEqual({ cash = 300 })
	end)

	it("takes the save as it is when that last write stays stuck", function()
		local first = claim(server, 300)
		sessionOf(first).Write()
		first.Cash = 450
		first.WhenPacked = function()
			cloud.Failures = math.huge
		end

		expect(claim(otherServer, 0).Raw).toEqual({ cash = 300 })
	end)

	it("gives nothing to a player who has left, and leaves the save where it is", function()
		local first = claim(otherServer, 300)

		expect(claim(server, 0, true).Session).toBeNil()

		expect(first.IsLost).toBe(false)
	end)

	it("tries a last write again until it is through", function()
		local first = claim(server, 300)
		cloud.Failures = 2
		sessionOf(first).Release()
		expect(first.IsOver).toBe(false)
		expect(cloud.Texts[KEY]).toBeNil()

		while not first.IsOver do
			task.wait()
		end

		expect(cloud.Texts[KEY]).toBe('{"cash":300}')
	end)

	-- ProfileStore 1.0.3 has this problem (its issue 25). SaveKeeper's specs
	-- show how our own code stays out of it.
	it("loses a last write when the same server claims the save too early", function()
		local first = claim(server, 300)
		sessionOf(first).Write()
		first.Cash = 450
		cloud.Failures = 1
		sessionOf(first).Release()

		local second = claim(server, 0)
		while not first.IsOver do
			task.wait()
		end

		expect(second.Raw).toEqual({ cash = 300 })
		expect(cloud.Texts[KEY]).toBe('{"cash":300}')
	end)

	it("puts an original away beside the save", function()
		expect(server.Store.KeepOriginal(KEY, { schema = 2, money = 300 })).toBe(true)
		cloud.Failures = 1
		expect(server.Store.KeepOriginal(KEY, { schema = 3 })).toBe(false)

		local original = HttpService:JSONDecode(cloud.Originals[KEY] :: string)
		expect(original).toEqual({ schema = 2, money = 300 })
		expect(cloud.Texts[KEY]).toBeNil()
	end)
end)
