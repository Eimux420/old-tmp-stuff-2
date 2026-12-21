--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NetRouter =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetRouter")
const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

type Remote = Remotes.Remote
type Arg = Remotes.Arg

local function remote(name: string, perSecond: number, args: { Arg }): Remote
	return { Name = name, FromClient = true, Unreliable = false, PerSecond = perSecond, Args = args }
end

-- Remotes made for these specs, one for each kind of argument.
const FIXTURES: { Remote } = {
	remote("Fit", 2, {
		{ Name = "partUid", Kinds = { "string" }, Optional = false, MaxLength = 12 },
		{ Name = "slotId", Kinds = { "string" }, Optional = false, MaxLength = 24 },
	}),
	remote("Bolt", 10, {
		{ Name = "bolt", Kinds = { "number" }, Optional = false, Whole = true, Min = 1, Max = 16 },
	}),
	remote("Steer", 20, { { Name = "value", Kinds = { "number" }, Optional = false } }),
	remote("Ping", 2, { { Name = "position", Kinds = { "Vector3" }, Optional = false } }),
	remote("Crew", 2, {
		{ Name = "action", Kinds = { "string" }, Optional = false, MaxLength = 16 },
		{ Name = "flag", Kinds = { "boolean" }, Optional = true },
	}),
	remote("Setting", 5, {
		{
			Name = "value",
			Kinds = { "boolean", "number", "string" },
			Optional = false,
			MaxLength = 16,
		},
	}),
	remote("Unstuck", 1 / 60, {}),
	{ Name = "Snapshot", FromClient = false, Unreliable = false, Args = {} },
}

-- Players are only keys to the router, so plain tables stand in for them.
const alice = {} :: any
const bob = {} :: any

type Call = { player: Player, args: { any } }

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
		table.insert(calls, { player = player, args = { ... } })
	end)
	return calls
end

-- Sends one message and says whether its handler got it.
local function delivers(name: string, ...: any): boolean
	local router = newRouter()
	local calls = record(router, name)
	router:Receive(alice, name, 0, ...)
	return #calls == 1
end

describe("NetRouter arguments", function()
	it("passes a message with the right arguments to the remote's handler", function()
		local router = newRouter()
		local calls = record(router, "Fit")

		router:Receive(alice, "Fit", 0, "k3f", "carb")

		expect(#calls).toBe(1)
		expect(calls[1].player).toBe(alice)
		expect(calls[1].args[1]).toBe("k3f")
		expect(calls[1].args[2]).toBe("carb")
	end)

	it("drops an argument of the wrong kind", function()
		expect(delivers("Fit", 5, "carb")).toBe(false)
		expect(delivers("Fit", "k3f", true)).toBe(false)
	end)

	it("drops too few or too many arguments", function()
		expect(delivers("Fit", "k3f")).toBe(false)
		expect(delivers("Fit", "k3f", "carb", "extra")).toBe(false)
		expect(delivers("Fit", "k3f", "carb", nil)).toBe(false)
	end)

	it("drops a string longer than its limit", function()
		expect(delivers("Fit", string.rep("a", 12), "carb")).toBe(true)
		expect(delivers("Fit", string.rep("a", 13), "carb")).toBe(false)
	end)

	it("drops a number that is NaN or infinite", function()
		expect(delivers("Steer", 0.5)).toBe(true)
		expect(delivers("Steer", 0 / 0)).toBe(false)
		expect(delivers("Steer", math.huge)).toBe(false)
		expect(delivers("Steer", -math.huge)).toBe(false)
	end)

	it("drops a whole number that is not whole or out of its range", function()
		expect(delivers("Bolt", 1)).toBe(true)
		expect(delivers("Bolt", 16)).toBe(true)
		expect(delivers("Bolt", 0)).toBe(false)
		expect(delivers("Bolt", 17)).toBe(false)
		expect(delivers("Bolt", 1.5)).toBe(false)
	end)

	it("drops tables and Instances", function()
		expect(delivers("Fit", {}, "carb")).toBe(false)
		expect(delivers("Setting", { "high" })).toBe(false)
		expect(delivers("Fit", "k3f", Instance.new("Folder"))).toBe(false)
	end)

	it("takes a Vector3 only when all its parts are finite", function()
		expect(delivers("Ping", Vector3.new(1, 2, 3))).toBe(true)
		expect(delivers("Ping", Vector3.new(0 / 0, 0, 0))).toBe(false)
		expect(delivers("Ping", Vector3.new(0, math.huge, 0))).toBe(false)
	end)

	it("lets a client leave out an optional argument", function()
		expect(delivers("Crew", "leave")).toBe(true)
		expect(delivers("Crew", "kick", true)).toBe(true)
		expect(delivers("Crew", "kick", "yes")).toBe(false)
	end)

	it("takes any of an argument's kinds", function()
		expect(delivers("Setting", true)).toBe(true)
		expect(delivers("Setting", 3)).toBe(true)
		expect(delivers("Setting", "high")).toBe(true)
		expect(delivers("Setting", string.rep("a", 17))).toBe(false)
		expect(delivers("Setting", Vector3.zero)).toBe(false)
	end)

	it("says whether arguments fit a remote, for the client to check before sending", function()
		expect(NetRouter.matches(FIXTURES[1], "k3f", "carb")).toBe(true)
		expect(NetRouter.matches(FIXTURES[1], "k3f")).toBe(false)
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
		expect(fits[5].player).toBe(bob)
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
