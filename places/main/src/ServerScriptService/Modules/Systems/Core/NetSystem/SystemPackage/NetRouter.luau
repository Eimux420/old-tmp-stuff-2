--!strict

const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

const NetArgs = require("./NetArgs")
const NetTypes = require("./NetTypes")

type Remote = NetTypes.Remote
type RateLimiter = RateLimiter.RateLimiter

-- File 04's kick rule, "50 times the limit for 10 seconds": calls are
-- counted in windows of 10 seconds, and 500 times a remote's limit in one
-- window, or 50 calls if that is more, disconnects the player. Nobody is
-- banned.
const KICK_WINDOW = 10
const KICK_TIMES_LIMIT = 500
const KICK_LEAST_CALLS = 50
const KICK_MESSAGE = "Your game sent too many messages, so it was disconnected. Please rejoin."
-- A message can reach the server sooner after the one before than it was
-- sent, because network delay varies. The server's bucket holds this many
-- seconds of calls more than the client's, so it takes every call the
-- client's own bucket let through.
const EARLY_SECONDS = 1

-- A handler gets only arguments that passed NetArgs, so it may type them.
export type Handler = (player: Player, ...any) -> ()
export type Kick = (player: Player, message: string) -> ()

type Window = {
	Start: number,
	Count: number,
}

-- What the router remembers about one player.
type PlayerState = {
	-- By remote name.
	Buckets: { [string]: RateLimiter? },
	Windows: { [string]: Window? },
	-- Messages the game's own client never sends: messages on a server
	-- remote, and messages with arguments NetArgs refuses.
	Invalid: Window,
	IsKicked: boolean,
}

--[[
	Checks every message from a client before a system sees it, on the
	server only, so clients never see the kick rule. Callers pass the time to
	Receive, so one router works with any clock.
]]
local Module = {}
Module.__index = Module

export type NetRouter = typeof(setmetatable(
	{} :: {
		Remotes: { [string]: Remote? },
		Handlers: { [string]: Handler? },
		Players: { [Player]: PlayerState? },
		Kick: Kick,
	},
	Module
))

local function stateOf(self: NetRouter, player: Player): PlayerState
	local state = self.Players[player]
	if state then
		return state
	end
	local newState = {
		Buckets = {},
		Windows = {},
		Invalid = { Start = -math.huge, Count = 0 },
		IsKicked = false,
	}
	self.Players[player] = newState
	return newState
end

-- The player's bucket for a client remote: its burst, and EARLY_SECONDS more
-- of calls.
local function bucketOf(state: PlayerState, remote: Remote): RateLimiter
	local bucket = state.Buckets[remote.Name]
	if bucket then
		return bucket
	end
	-- Module.new checked that every client remote has both.
	local perSecond = remote.PerSecond :: number
	local burst = remote.Burst :: number
	local newBucket = RateLimiter.new(perSecond, burst + EARLY_SECONDS * perSecond)
	state.Buckets[remote.Name] = newBucket
	return newBucket
end

local function windowOf(state: PlayerState, name: string): Window
	local window = state.Windows[name]
	if window then
		return window
	end
	local newWindow = { Start = -math.huge, Count = 0 }
	state.Windows[name] = newWindow
	return newWindow
end

-- Counts one call at time now, and says whether the window's count has
-- reached limit.
local function countReaches(window: Window, now: number, limit: number): boolean
	if now - window.Start >= KICK_WINDOW then
		window.Start = now
		window.Count = 0
	end
	window.Count += 1
	return window.Count >= limit
end

local function kickOut(self: NetRouter, player: Player, state: PlayerState)
	state.IsKicked = true
	self.Kick(player, KICK_MESSAGE)
end

-- Whether a remote has a limit above 0 and a burst of at least 1. NaN fails
-- both comparisons.
local function hasLimits(remote: Remote): boolean
	local perSecond, burst = remote.PerSecond, remote.Burst
	return perSecond ~= nil and perSecond > 0 and burst ~= nil and burst >= 1
end

--[[
	Makes a router for the remotes. kick is how it disconnects a player. A
	client remote without a limit above 0 and a burst of at least 1 is a
	coder's mistake and errors.
]]
function Module.new(remotes: { Remote }, kick: Kick): NetRouter
	local byName: { [string]: Remote? } = {}
	for _, remote in remotes do
		if remote.IsFromClient and not hasLimits(remote) then
			error(
				`[Net] client remote {remote.Name} needs a limit above 0 and a burst of at least 1`,
				2
			)
		end
		byName[remote.Name] = remote
	end
	return setmetatable({ Remotes = byName, Handlers = {}, Players = {}, Kick = kick }, Module)
end

--[[
	Sets the one function that gets a client remote's messages. A second
	handler for one remote, or a name that is not a client remote, is a coder's
	mistake. It errors at level 3, the system that called NetServerService:On.
]]
function Module.On(self: NetRouter, name: string, handler: Handler)
	local remote = self.Remotes[name]
	if remote == nil or not remote.IsFromClient then
		error(`[Net] {name} is not a client remote`, 3)
	end
	if self.Handlers[name] ~= nil then
		error(`[Net] {name} already has a handler`, 3)
	end
	self.Handlers[name] = handler
end

--[[
	Runs one message from player on the named remote at time now (in seconds)
	through the checks, then passes it to the remote's handler. A message that
	fails a check is dropped without an answer.
]]
function Module.Receive(self: NetRouter, player: Player, name: string, now: number, ...: unknown)
	local state = stateOf(self, player)
	if state.IsKicked then
		return
	end
	local remote = self.Remotes[name]
	if remote == nil or not remote.IsFromClient then
		if countReaches(state.Invalid, now, KICK_LEAST_CALLS) then
			kickOut(self, player, state)
		end
		return
	end
	-- new checked that every client remote has a limit.
	local perSecond = remote.PerSecond :: number

	-- 1. The rate limit.
	local isAllowed = bucketOf(state, remote):TryConsume(now)

	-- 2. The kick rule, which counts dropped calls too.
	local kickAt = math.max(KICK_TIMES_LIMIT * perSecond, KICK_LEAST_CALLS)
	if countReaches(windowOf(state, name), now, kickAt) then
		kickOut(self, player, state)
		return
	end
	if not isAllowed then
		return
	end

	-- 3. The arguments.
	if not NetArgs.matches(remote, ...) then
		if countReaches(state.Invalid, now, KICK_LEAST_CALLS) then
			kickOut(self, player, state)
		end
		return
	end

	-- 4. The handler.
	local handler = self.Handlers[name]
	if handler then
		handler(player, ...)
	end
end

--[[
	Forgets everything about a player who left.
]]
function Module.Forget(self: NetRouter, player: Player)
	self.Players[player] = nil
end

return Module
