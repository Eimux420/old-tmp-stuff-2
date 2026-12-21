--!strict

const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

const NetTypes = require("./NetTypes")

type Remote = NetTypes.Remote
type RateLimiter = RateLimiter.RateLimiter

export type Handler = (...any) -> ()

--[[
	How the router reaches a remote's event once it has come: Connect hears
	the event's messages, and Fire sends one to the server.
]]
export type Link = {
	Connect: (handler: Handler) -> (),
	Fire: (...any) -> (),
}

type Listener = { Handler: Handler, IsStopped: boolean }

type Send = { n: number, [number]: any }

type RemoteState = {
	Remote: Remote,
	-- Set once the remote's event has come.
	Link: Link?,
	IsConnected: boolean,
	-- A new list each time a listener is added or removed, so a message being
	-- passed on never sees the list change under it.
	Listeners: { Listener },
	-- Reliable sends that wait for the remote, oldest first.
	WaitingSends: { Send },
	Bucket: RateLimiter?,
}

--[[
	Holds the client's side of every remote: each client remote's limit, the
	sends and listeners that wait for a remote's event to come, and the one
	connection to each server remote that passes its messages to every
	listener. Roblox keeps the messages that come before anything connects and
	gives them to the first connection only, so the router's own connection is
	that first one. Callers pass the time to Send and Arrive, so one router
	works with any clock.
]]
local Module = {}
Module.__index = Module

export type NetClientRouter = typeof(setmetatable(
	{} :: {
		States: { [string]: RemoteState? },
	},
	Module
))

function Module.new(remotes: { Remote }): NetClientRouter
	local states: { [string]: RemoteState? } = {}
	for _, remote in remotes do
		states[remote.Name] = {
			Remote = remote,
			Link = nil,
			IsConnected = false,
			Listeners = {},
			WaitingSends = {},
			Bucket = nil,
		}
	end
	return setmetatable({ States = states }, Module)
end

-- A remote's state. Level 3 is the code that called the router.
local function stateOf(self: NetClientRouter, name: string): RemoteState
	local state = self.States[name]
	if state == nil then
		error(`[Net] {name} is not in the remote list`, 3)
	end
	return state
end

-- A client remote's bucket, the same size as the server's without its
-- allowance for network delay.
local function bucketOf(state: RemoteState): RateLimiter
	local bucket = state.Bucket
	if bucket then
		return bucket
	end
	-- NetRouter.new checks on the server that every client remote has both.
	local newBucket =
		RateLimiter.new(state.Remote.PerSecond :: number, state.Remote.Burst :: number)
	state.Bucket = newBucket
	return newBucket
end

-- Makes the one connection that passes a remote's messages to its listeners.
local function connect(state: RemoteState, link: Link)
	state.IsConnected = true
	link.Connect(function(...: any)
		for _, listener in state.Listeners do
			if not listener.IsStopped then
				-- Each listener in its own thread, as a connection of its own
				-- would be, so one that errors or waits holds up no other.
				task.spawn(listener.Handler, ...)
			end
		end
	end)
end

--[[
	Sends a client remote's message at time now, or holds it until the remote
	comes. Returns false when the message was over the remote's limit and was
	dropped. An unreliable message that comes before its remote is dropped
	too, as it would be out of date by then.
]]
function Module.Send(self: NetClientRouter, name: string, now: number, ...: any): boolean
	local state = stateOf(self, name)
	local link = state.Link
	if link then
		if not bucketOf(state):TryConsume(now) then
			return false
		end
		link.Fire(...)
		return true
	end
	if state.Remote.IsUnreliable then
		return true
	end
	-- The waiting sends reach the server at once, and it takes no more than a
	-- burst at once.
	if #state.WaitingSends >= (state.Remote.Burst :: number) then
		return false
	end
	table.insert(state.WaitingSends, table.pack(...))
	return true
end

--[[
	Calls handler with the arguments of every message on a server remote.
	Listeners that wait for the remote also hear the messages Roblox kept
	before it came. Returns a function that stops listening.
]]
function Module.Listen(self: NetClientRouter, name: string, handler: Handler): () -> ()
	local state = stateOf(self, name)
	local listener: Listener = { Handler = handler, IsStopped = false }
	local listeners = table.clone(state.Listeners)
	table.insert(listeners, listener)
	state.Listeners = listeners
	-- A remote that came while nobody listened is connected for its first
	-- listener, so Roblox keeps its early messages until then.
	local link = state.Link
	if link and not state.IsConnected then
		connect(state, link)
	end
	return function()
		if listener.IsStopped then
			return
		end
		listener.IsStopped = true
		local kept = table.clone(state.Listeners)
		local index = table.find(kept, listener)
		if index then
			table.remove(kept, index)
		end
		state.Listeners = kept
	end
end

--[[
	Takes a remote's event once it has come to this client, at time now. Sends
	the messages that waited for it, and connects it if anyone listens. A
	remote that comes a second time is ignored.
]]
function Module.Arrive(self: NetClientRouter, name: string, link: Link, now: number)
	local state = self.States[name]
	if state == nil or state.Link ~= nil then
		return
	end
	state.Link = link
	if #state.Listeners > 0 then
		connect(state, link)
	end
	local sends = state.WaitingSends
	state.WaitingSends = {}
	for _, send in sends do
		if bucketOf(state):TryConsume(now) then
			link.Fire(table.unpack(send, 1, send.n))
		end
	end
end

return Module
