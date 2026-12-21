--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NetRouter =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetRouter")
const NetTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetTypes")

type Arg = NetTypes.Arg
type Remote = NetTypes.Remote

local function remote(name: string, perSecond: number, args: { Arg }): Remote
	return {
		Name = name,
		IsFromClient = true,
		IsUnreliable = false,
		PerSecond = perSecond,
		Args = args,
	}
end

-- Remotes made for these specs.
const FIXTURES: { Remote } = {
	remote("Fit", 2, {
		{ Name = "partUid", Kinds = { "string" }, IsOptional = false, MaxLength = 12 },
		{ Name = "slotId", Kinds = { "string" }, IsOptional = false, MaxLength = 24 },
	}),
	remote("Bolt", 10, {
		{
			Name = "bolt",
			Kinds = { "number" },
			IsOptional = false,
			IsWhole = true,
			Min = 1,
			Max = 16,
		},
	}),
	remote("Steer", 20, { { Name = "value", Kinds = { "number" }, IsOptional = false } }),
	remote("Unstuck", 1 / 60, {}),
	{ Name = "Snapshot", IsFromClient = false, IsUnreliable = false, Args = {} },
}

-- Players are only keys to the router, so plain tables stand in for them.
const alice = {} :: any
const bob = {} :: any

type Call = { Player: Player, Args: { any } }

local function newRouter(): (NetRouter.NetRouter, { Player })
	local kicked: { Player } = {}
	local router = NetRouter.new(FIXTURES, function(player: Player, _message: string)
		table.insert(kicked, player)
	end)
	return router, kicked
end

-- Records every message a handler gets for the remote name.
local function record(router: NetRouter.NetRouter, name: string): { Call }
	local calls: { Call } = {}
	router:On(name, function(player: Player, ...: any)
		table.insert(calls, { Player = player, Args = { ... } })
	end)
	return calls
end

describe("NetRouter arguments", function()
	it("passes a message with the right arguments to the remote's handler", function()
		local router = newRouter()
		local calls = record(router, "Fit")

		router:Receive(alice, "Fit", 0, "k3f", "carb")

		expect(calls).toEqual({ { Player = alice, Args = { "k3f", "carb" } } })
	end)

	it("drops a message with arguments that NetArgs refuses", function()
		local router = newRouter()
		local calls = record(router, "Fit")

		router:Receive(alice, "Fit", 0, "k3f", 5)

		expect(calls).toEqual({})
	end)
end)

describe("NetRouter rate limits", function()
	it("lets a player send twice the limit at once, then refills at the limit", function()
		local router = newRouter()
		local calls = record(router, "Fit") -- 2 a second, so 4 at once

		for _ = 1, 5 do
			router:Receive(alice, "Fit", 0, "k3f", "carb")
		end
		expect(#calls).toBe(4)

		-- Half a second later, one more call has refilled.
		router:Receive(alice, "Fit", 0.5, "k3f", "carb")
		router:Receive(alice, "Fit", 0.5, "k3f", "carb")
		expect(#calls).toBe(5)
	end)

	it("lets a remote slower than one a second send one call at once", function()
		local router = newRouter()
		local calls = record(router, "Unstuck") -- 1 a minute

		router:Receive(alice, "Unstuck", 0)
		router:Receive(alice, "Unstuck", 30)
		expect(#calls).toBe(1)

		router:Receive(alice, "Unstuck", 61)
		expect(#calls).toBe(2)
	end)

	it("spends a call on a message with wrong arguments too", function()
		local router = newRouter()
		local calls = record(router, "Fit")

		for _ = 1, 4 do
			router:Receive(alice, "Fit", 0, 5, 5)
		end
		router:Receive(alice, "Fit", 0, "k3f", "carb")

		expect(#calls).toBe(0)
	end)

	it("keeps a separate count for each player and each remote", function()
		local router = newRouter()
		local fits = record(router, "Fit")
		local bolts = record(router, "Bolt")

		for _ = 1, 5 do
			router:Receive(alice, "Fit", 0, "k3f", "carb")
		end
		router:Receive(bob, "Fit", 0, "k3f", "carb")
		router:Receive(alice, "Bolt", 0, 1)

		expect(#fits).toBe(5)
		expect(fits[5].Player).toBe(bob)
		expect(#bolts).toBe(1)
	end)

	it("starts a player who left and came back with full counts", function()
		local router = newRouter()
		local calls = record(router, "Fit")
		for _ = 1, 5 do
			router:Receive(alice, "Fit", 0, "k3f", "carb")
		end

		router:Forget(alice)
		router:Receive(alice, "Fit", 0, "k3f", "carb")

		expect(#calls).toBe(5)
	end)
end)

-- Sends count messages on Fit, 100 in each whole second from second `from`.
local function flood(router: NetRouter.NetRouter, from: number, count: number)
	for call = 0, count - 1 do
		router:Receive(alice, "Fit", from + call // 100, "k3f", "carb")
	end
end

describe("NetRouter kick rule", function()
	it("kicks a player who sends 500 times the limit in 10 seconds, and not before", function()
		local router, kicked = newRouter()
		record(router, "Fit") -- 2 a second, so the kick comes at 1,000 calls

		flood(router, 0, 999)
		expect(#kicked).toBe(0)

		router:Receive(alice, "Fit", 9.5, "k3f", "carb")
		expect(kicked).toEqual({ alice })
	end)

	it("never kicks for fewer than 50 calls in 10 seconds", function()
		local router, kicked = newRouter()
		record(router, "Unstuck") -- 500 times 1 a minute is under 50

		for _ = 1, 49 do
			router:Receive(alice, "Unstuck", 0)
		end
		expect(#kicked).toBe(0)

		router:Receive(alice, "Unstuck", 0)
		expect(kicked).toEqual({ alice })
	end)

	it("starts counting again every 10 seconds", function()
		local router, kicked = newRouter()
		record(router, "Fit")

		flood(router, 0, 999)
		flood(router, 10, 999)

		expect(#kicked).toBe(0)
	end)

	it("kicks a player who sends 50 messages in 10 seconds that the game never sends", function()
		local router, kicked = newRouter()
		record(router, "Steer")

		-- Wrong arguments, slow enough for the limit, and messages on a server remote.
		for call = 1, 25 do
			router:Receive(alice, "Steer", call / 10, "left")
		end
		for _ = 1, 24 do
			router:Receive(alice, "Snapshot", 3)
		end
		expect(#kicked).toBe(0)

		router:Receive(alice, "Snapshot", 3)
		expect(kicked).toEqual({ alice })
	end)

	it("tells the kicked player why, calmly", function()
		local message = nil
		local router = NetRouter.new(FIXTURES, function(_player: Player, text: string)
			message = text
		end)

		for _ = 1, 50 do
			router:Receive(alice, "Unstuck", 0)
		end

		expect(message).toBe(
			"Your game sent too many messages, so it was disconnected. Please rejoin."
		)
	end)

	it("drops every later message from a kicked player, and kicks once", function()
		local router, kicked = newRouter()
		local unstucks = record(router, "Unstuck")
		local fits = record(router, "Fit")
		for _ = 1, 50 do
			router:Receive(alice, "Unstuck", 0)
		end

		router:Receive(alice, "Unstuck", 120)
		router:Receive(alice, "Fit", 120, "k3f", "carb")

		expect(#unstucks).toBe(1)
		expect(#fits).toBe(0)
		expect(#kicked).toBe(1)
	end)
end)

describe("NetRouter handlers", function()
	it("takes one handler per remote", function()
		local router = newRouter()
		router:On("Fit", function() end)

		expect(function()
			router:On("Fit", function() end)
		end).toThrow("Fit")
	end)

	it("refuses a handler for a name that is not a client remote", function()
		local router = newRouter()

		expect(function()
			router:On("Fly", function() end)
		end).toThrow("Fly")
		expect(function()
			router:On("Snapshot", function() end)
		end).toThrow("Snapshot")
	end)

	it("refuses a client remote without a limit above 0", function()
		local function routerWith(perSecond: number?)
			return function()
				NetRouter.new({
					{
						Name = "Fly",
						IsFromClient = true,
						IsUnreliable = false,
						PerSecond = perSecond,
						Args = {},
					},
				}, function() end)
			end
		end

		expect(routerWith(nil)).toThrow("Fly")
		expect(routerWith(0)).toThrow("Fly")
		expect(routerWith(0 / 0)).toThrow("Fly")
	end)

	it("drops a message for a remote with no handler yet, without an error", function()
		local router = newRouter()

		expect(function()
			router:Receive(alice, "Fit", 0, "k3f", "carb")
		end).never.toThrow()
	end)

	it("drops a message on a server remote or a name it does not know", function()
		local router = newRouter()

		expect(function()
			router:Receive(alice, "Snapshot", 0)
			router:Receive(alice, "Fly", 0)
		end).never.toThrow()
	end)
end)
