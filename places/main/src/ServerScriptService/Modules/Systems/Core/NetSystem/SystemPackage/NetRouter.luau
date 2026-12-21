--!strict

const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")
const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

type Remote = Remotes.Remote
type Arg = Remotes.Arg

-- File 04's kick rule, "50 times the limit for 10 seconds": calls are counted
-- in windows of 10 seconds, and 500 times the limit in one window, or 50 calls
-- if that is more, disconnects the player. Nobody is banned.
const KICK_WINDOW = 10
const KICK_TIMES_LIMIT = 500
const KICK_LEAST_CALLS = 50
const KICK_MESSAGE = "Your game sent too many messages, so it was disconnected. Please rejoin."

export type Handler = (player: Player, ...any) -> ()
export type Kick = (player: Player, message: string) -> ()

type Window = {
	Start: number,
	Count: number,
}

-- What the router remembers about one player, by remote name.
type PlayerState = {
	Buckets: { [string]: RateLimiter.RateLimiter },
	Windows: { [string]: Window },
	Kicked: boolean,
}

local Module = {}
Module.__index = Module

export type NetRouter = typeof(setmetatable(
	{} :: {
		Remotes: { [string]: Remote },
		Handlers: { [string]: Handler },
		Players: { [Player]: PlayerState },
		Kick: Kick,
	},
	Module
))

local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function fitsKind(arg: Arg, kind: string, value: unknown): boolean
	if kind == "string" then
		if typeof(value) ~= "string" then
			return false
		end
		local maxLength = arg.MaxLength
		return maxLength == nil or #value <= maxLength
	elseif kind == "number" then
		if typeof(value) ~= "number" or not isFinite(value) then
			return false
		end
		local min, max = arg.Min, arg.Max
		if arg.Whole and value % 1 ~= 0 then
			return false
		end
		return (min == nil or value >= min) and (max == nil or value <= max)
	elseif kind == "boolean" then
		return typeof(value) == "boolean"
	elseif kind == "Vector3" then
		if typeof(value) ~= "Vector3" then
			return false
		end
		return isFinite(value.X) and isFinite(value.Y) and isFinite(value.Z)
	end
	return false
end

local function fitsArg(arg: Arg, value: unknown): boolean
	if value == nil then
		return arg.Optional
	end
	for _, kind in arg.Kinds do
		if fitsKind(arg, kind, value) then
			return true
		end
	end
	return false
end

--[[
	Says whether the arguments are exactly the remote's: no more of them, each
	of its listed kind and size, and none missing unless it is optional.
]]
function Module.matches(remote: Remote, ...: any): boolean
	local args = remote.Args
	if select("#", ...) > #args then
		return false
	end
	for index, arg in args do
		if not fitsArg(arg, (select(index, ...))) then
			return false
		end
	end
	return true
end

--[[
	Checks every message from a client before a system sees it. kick is how
	the router disconnects a player; callers pass the time to Receive, so one
	router works with any clock.
]]
function Module.new(remotes: { Remote }, kick: Kick): NetRouter
	local byName: { [string]: Remote } = {}
	for _, remote in remotes do
		byName[remote.Name] = remote
	end
	return setmetatable({ Remotes = byName, Handlers = {}, Players = {}, Kick = kick }, Module)
end

--[[
	Sets the one function that gets a client remote's messages. A second
	handler for one remote, or a name that is not a client remote, is a coder's
	mistake and errors.
]]
function Module.On(self: NetRouter, name: string, handler: Handler)
	local remote = self.Remotes[name]
	if remote == nil or not remote.FromClient then
		error(`[Net] {name} is not a client remote in Shared/Remotes`, 2)
	end
	if self.Handlers[name] ~= nil then
		error(`[Net] {name} already has a handler`, 2)
	end
	self.Handlers[name] = handler
end

--[[
	Runs one message from player on the named remote at time now (in seconds)
	through the checks, then passes it to the remote's handler. A message that
	fails a check is dropped without an answer.
]]
function Module.Receive(self: NetRouter, player: Player, name: string, now: number, ...: any)
	local remote = self.Remotes[name]
	local perSecond = remote and remote.PerSecond
	if remote == nil or not remote.FromClient or perSecond == nil then
		return
	end
	local state = self.Players[player]
	if state == nil then
		state = { Buckets = {}, Windows = {}, Kicked = false }
		self.Players[player] = state
	end
	if state.Kicked then
		return
	end

	-- 1. The rate limit: a bucket that holds twice the limit, at least 1 call.
	local bucket = state.Buckets[name]
	if not bucket then
		bucket = RateLimiter.new(perSecond, math.max(2 * perSecond, 1))
		state.Buckets[name] = bucket
	end
	local allowed = bucket:TryConsume(now)

	-- 2. The kick rule, which counts dropped calls too.
	local window = state.Windows[name]
	if window == nil or now - window.Start >= KICK_WINDOW then
		window = { Start = now, Count = 0 }
		state.Windows[name] = window
	end
	window.Count += 1
	if window.Count >= math.max(KICK_TIMES_LIMIT * perSecond, KICK_LEAST_CALLS) then
		state.Kicked = true
		self.Kick(player, KICK_MESSAGE)
		return
	end
	if not allowed then
		return
	end

	-- 3. The arguments.

	if not Module.matches(remote, ...) then
		return
	end
	-- 4. The handler.
	local handler = self.Handlers[name]
	if handler == nil then
		return
	end
	handler(player, ...)
end

--[[
	Forgets everything about a player who left.
]]
function Module.Forget(self: NetRouter, player: Player)
	self.Players[player] = nil
end

return Module
