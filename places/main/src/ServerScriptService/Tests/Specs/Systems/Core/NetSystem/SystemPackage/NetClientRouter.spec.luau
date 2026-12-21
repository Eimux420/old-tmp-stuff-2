--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NetClientRouter = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientRouter"
)
const NetTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetTypes")

type Remote = NetTypes.Remote
type Message = { n: number, [number]: any }

-- Remotes made for these specs. The router leaves the arguments to
-- NetClientService, so these list none.
const FIXTURES: { Remote } = {
	{
		Name = "Fit",
		IsFromClient = true,
		IsUnreliable = false,
		PerSecond = 2,
		Burst = 4,
		Args = {},
	},
	{
		Name = "Steer",
		IsFromClient = true,
		IsUnreliable = true,
		PerSecond = 20,
		Burst = 40,
		Args = {},
	},
	{ Name = "Snapshot", IsFromClient = false, IsUnreliable = false, Args = {} },
}

type FakeEvent = {
	Link: NetClientRouter.Link,
	-- The messages the client sent, oldest first.
	Sent: { { any } },
	-- A message from the server reaching this client.
	Receive: (...any) -> (),
}

--[[
	Stands in for a remote's event on a client. Like Roblox's, it keeps the
	messages that come before anything is connected, and gives them all to the
	first connection only.
]]
local function fakeEvent(): FakeEvent
	local handlers: { (...any) -> () } = {}
	local kept: { Message } = {}
	local sent: { { any } } = {}
	return {
		Link = {
			Connect = function(handler: (...any) -> ())
				table.insert(handlers, handler)
				if #handlers == 1 then
					for _, message in kept do
						handler(table.unpack(message, 1, message.n))
					end
					table.clear(kept)
				end
			end,
			Fire = function(...: any)
				table.insert(sent, { ... })
			end,
		},
		Sent = sent,
		Receive = function(...: any)
			if #handlers == 0 then
				table.insert(kept, table.pack(...))
			end
			for _, handler in handlers do
				handler(...)
			end
		end,
	}
end

-- Listens to a remote. Returns the first argument of every message heard, and
-- the function that stops listening.
local function hear(router: NetClientRouter.NetClientRouter, name: string): ({ any }, () -> ())
	local heard: { any } = {}
	local stop = router:Listen(name, function(first: any)
		table.insert(heard, first)
	end)
	return heard, stop
end

describe("NetClientRouter listeners", function()
	it("gives a message that came before the router connected to every listener", function()
		local router = NetClientRouter.new(FIXTURES)
		local first = hear(router, "Snapshot")
		local second = hear(router, "Snapshot")
		local event = fakeEvent()

		event.Receive("farm")
		router:Arrive("Snapshot", event.Link, 0)

		expect(first).toEqual({ "farm" })
		expect(second).toEqual({ "farm" })
	end)

	it("keeps the early messages for the first listener when nobody waited", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()

		event.Receive("farm")
		router:Arrive("Snapshot", event.Link, 0)
		local heard = hear(router, "Snapshot")

		expect(heard).toEqual({ "farm" })
	end)

	it("gives every later message to every listener, before and after the remote came", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()
		local early = hear(router, "Snapshot")
		router:Arrive("Snapshot", event.Link, 0)
		local late = hear(router, "Snapshot")

		event.Receive("farm")

		expect(early).toEqual({ "farm" })
		expect(late).toEqual({ "farm" })
	end)

	it("stops giving messages to a listener that stopped, and only to it", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()
		local stopped, stop = hear(router, "Snapshot")
		local kept = hear(router, "Snapshot")
		router:Arrive("Snapshot", event.Link, 0)

		stop()
		-- A second stop does nothing.
		stop()
		event.Receive("farm")

		expect(stopped).toEqual({})
		expect(kept).toEqual({ "farm" })
	end)
end)

describe("NetClientRouter sends", function()
	it("sends a message once its remote has come", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()
		router:Arrive("Fit", event.Link, 0)

		expect(router:Send("Fit", 0, "k3f")).toBe(true)
		expect(event.Sent).toEqual({ { "k3f" } })
	end)

	it("holds sends until their remote comes, then sends them in order", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()

		router:Send("Fit", 0, "k3f")
		router:Send("Fit", 0, "u2")
		expect(event.Sent).toEqual({})

		router:Arrive("Fit", event.Link, 5)
		expect(event.Sent).toEqual({ { "k3f" }, { "u2" } })
	end)

	it("holds at most the remote's burst, as the server takes no more at once", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()

		local held: { boolean } = {}
		for _ = 1, 5 do
			table.insert(held, router:Send("Fit", 0, "k3f"))
		end
		router:Arrive("Fit", event.Link, 0)

		expect(held).toEqual({ true, true, true, true, false })
		expect(#event.Sent).toBe(4)
	end)

	it("drops an unreliable send that comes before its remote", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()

		router:Send("Steer", 0, 0.5)
		router:Arrive("Steer", event.Link, 0)

		expect(event.Sent).toEqual({})
	end)

	it("drops a send over the limit, counting the sends that waited", function()
		local router = NetClientRouter.new(FIXTURES)
		local event = fakeEvent()
		for _ = 1, 4 do
			router:Send("Fit", 0, "k3f")
		end
		router:Arrive("Fit", event.Link, 0)

		expect(router:Send("Fit", 0, "k3f")).toBe(false)
		-- Half a second later, one more call has refilled.
		expect(router:Send("Fit", 0.5, "k3f")).toBe(true)
		expect(#event.Sent).toBe(5)
	end)
end)
