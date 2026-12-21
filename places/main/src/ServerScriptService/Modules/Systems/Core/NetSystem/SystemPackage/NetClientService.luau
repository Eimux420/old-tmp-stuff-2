--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

const NetArgs = require("./NetArgs")
const NetSharedService = require("./NetSharedService")
const NetTypes = require("./NetTypes")

-- Seconds before a warning that the server's Remotes folder has not come.
const SLOW_FOLDER = 30
-- The most sends that wait for their remotes, so a client that never gets
-- them does not keep every send.
const MOST_WAITING_SENDS = 100

--[[
	Sends client remotes and listens to server remotes. It finds the server's
	remotes in the background, so it never holds up the Module Loader; until a
	remote arrives, its listeners and reliable sends wait in order. A send over
	its remote's limit is dropped here, as the server would drop it, so the
	game's own client never comes near the kick rule.
]]
local Module = setmetatable({}, NetSharedService)
Module.__index = Module

type Listener = {
	Handler: (...any) -> (),
	Connection: RBXScriptConnection?,
	IsStopped: boolean,
}

type Send = { n: number, [number]: any }

-- Each remote's event once it has arrived, by remote name.
const events: { [string]: RemoteEvent? } = {}
-- Listeners and sends that wait for their remote, by remote name.
const waitingListeners: { [string]: { Listener }? } = {}
const waitingSends: { [string]: { Send }? } = {}
local waitingSendCount = 0
-- Each client remote's limit, the same as the server's.
const buckets: { [string]: RateLimiter.RateLimiter? } = {}

local function bucketOf(remote: NetTypes.Remote): RateLimiter.RateLimiter
	local bucket = buckets[remote.Name]
	if bucket then
		return bucket
	end
	-- Every client remote has a limit: NetRouter.new checks it on the server.
	local perSecond = remote.PerSecond :: number
	local newBucket = RateLimiter.new(perSecond, math.max(2 * perSecond, 1))
	buckets[remote.Name] = newBucket
	return newBucket
end

local function holdSend(name: string, send: Send)
	local sends = waitingSends[name]
	if sends then
		table.insert(sends, send)
	else
		waitingSends[name] = { send }
	end
	waitingSendCount += 1
end

local function arrive(name: string, event: RemoteEvent)
	events[name] = event
	local listeners = waitingListeners[name]
	waitingListeners[name] = nil
	if listeners then
		for _, listener in listeners do
			if not listener.IsStopped then
				listener.Connection = event.OnClientEvent:Connect(listener.Handler)
			end
		end
	end
	local sends = waitingSends[name]
	waitingSends[name] = nil
	if sends then
		for _, send in sends do
			waitingSendCount -= 1
			event:FireServer(table.unpack(send, 1, send.n))
		end
	end
end

local function waitForFolder(): Instance
	local folder = ReplicatedStorage:WaitForChild("Remotes", SLOW_FOLDER)
	if folder then
		return folder
	end
	warn(`[Net] the Remotes folder has not come after {SLOW_FOLDER} seconds; still waiting`)
	return ReplicatedStorage:WaitForChild("Remotes")
end

--[[
	Sends a client remote to the server. A name that is not a client remote,
	or arguments that do not match its entry, are a coder's mistake and error
	here, where Studio shows it, instead of being dropped by the server
	without a word.
]]
function Module:Fire(name: string, ...: any)
	local remote = self:GetRemote(name)
	if remote == nil or not remote.IsFromClient then
		error(`[Net] {name} is not a client remote`, 2)
	end
	if not NetArgs.matches(remote, ...) then
		error(`[Net] the arguments for {name} do not match its entry in the remote list`, 2)
	end
	if not bucketOf(remote):TryConsume(os.clock()) then
		if RunService:IsStudio() then
			warn(`[Net] {name} was sent more often than its limit, so a send was dropped`)
		end
		return
	end
	local event = events[name]
	if event then
		event:FireServer(...)
	elseif not remote.IsUnreliable and waitingSendCount < MOST_WAITING_SENDS then
		-- An unreliable send would be out of date by the time its remote came.
		holdSend(name, table.pack(...))
	end
end

--[[
	Calls handler with the arguments of every message on a server remote.
	Returns a function that stops listening.
]]
function Module:Listen(name: string, handler: (...any) -> ()): () -> ()
	local remote = self:GetRemote(name)
	if remote == nil or remote.IsFromClient then
		error(`[Net] {name} is not a server remote`, 2)
	end
	local listener: Listener = { Handler = handler, Connection = nil, IsStopped = false }
	local event = events[name]
	if event then
		listener.Connection = event.OnClientEvent:Connect(handler)
	else
		local listeners = waitingListeners[name]
		if listeners then
			table.insert(listeners, listener)
		else
			waitingListeners[name] = { listener }
		end
	end
	return function()
		listener.IsStopped = true
		local connection = listener.Connection
		if connection then
			connection:Disconnect()
		end
	end
end

function Module:Start()
	local remotes = self:GetRemotes()
	task.spawn(function()
		local folder = waitForFolder()
		-- A remote can reach this client after its folder, so each one is
		-- waited for on its own.
		for _, remote in remotes do
			task.spawn(function()
				local event = folder:WaitForChild(remote.Name)
				if event:IsA("RemoteEvent") or event:IsA("UnreliableRemoteEvent") then
					-- The type checker knows no type the two kinds share.
					arrive(remote.Name, event :: RemoteEvent)
				end
			end)
		end
	end)
end

return Module
