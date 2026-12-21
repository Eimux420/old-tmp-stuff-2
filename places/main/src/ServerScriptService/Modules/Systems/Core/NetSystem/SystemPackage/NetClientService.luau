--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

const NetRouter = require("./NetRouter")

-- Seconds to wait for the server's Remotes folder.
const FOLDER_WAIT = 30

--[[
	Sends client remotes and listens to server remotes. It finds the server's
	Remotes folder in the background, so it never holds up the Module Loader;
	until then, sends and listeners wait in order.
]]
local Module = {}

type Listener = {
	Name: string,
	Handler: (...any) -> (),
}

local folder: Instance? = nil
local gaveUp = false
const waitingSends: { { n: number, [number]: any } } = {}
const waitingListeners: { Listener } = {}

--[[
	The server's event for a remote. Both kinds of remote event have the same
	FireServer and OnClientEvent, but the type checker knows no type they
	share, so an unreliable one is typed as a RemoteEvent too.
]]
local function findEvent(remotes: Instance, name: string): RemoteEvent?
	local event = remotes:FindFirstChild(name)
	if event and (event:IsA("RemoteEvent") or event:IsA("UnreliableRemoteEvent")) then
		return event :: RemoteEvent
	end
	return nil
end

local function sendNow(remotes: Instance, name: string, ...: any)
	local event = findEvent(remotes, name)
	if event then
		event:FireServer(...)
	end
end

local function listenNow(remotes: Instance, name: string, handler: (...any) -> ())
	local event = findEvent(remotes, name)
	if event then
		event.OnClientEvent:Connect(handler)
	end
end

--[[
	Sends a client remote to the server. Arguments that do not match
	Shared/Remotes are a coder's mistake and error here, where Studio shows
	it, instead of being dropped by the server without a word.
]]
function Module:Fire(name: string, ...: any)
	local remote = Remotes.ByName[name]
	if remote == nil or not remote.FromClient then
		error(`[Net] {name} is not a client remote in Shared/Remotes`, 2)
	end
	if not NetRouter.matches(remote, ...) then
		error(`[Net] the arguments for {name} do not match its entry in Shared/Remotes`, 2)
	end
	local remotes = folder
	if remotes then
		sendNow(remotes, name, ...)
	elseif not gaveUp then
		table.insert(waitingSends, table.pack(name, ...))
	end
end

--[[
	Calls handler with the arguments of every message on a server remote.
]]
function Module:Listen(name: string, handler: (...any) -> ())
	local remote = Remotes.ByName[name]
	if remote == nil or remote.FromClient then
		error(`[Net] {name} is not a server remote in Shared/Remotes`, 2)
	end
	local remotes = folder
	if remotes then
		listenNow(remotes, name, handler)
	elseif not gaveUp then
		table.insert(waitingListeners, { Name = name, Handler = handler })
	end
end

function Module:Start()
	task.spawn(function()
		local remotes = ReplicatedStorage:WaitForChild("Remotes", FOLDER_WAIT)
		if remotes == nil then
			gaveUp = true
			table.clear(waitingSends)
			table.clear(waitingListeners)
			warn(`[Net] the Remotes folder did not arrive in {FOLDER_WAIT} seconds`)
			return
		end
		folder = remotes
		for _, listener in waitingListeners do
			listenNow(remotes, listener.Name, listener.Handler)
		end
		table.clear(waitingListeners)
		for _, send in waitingSends do
			sendNow(remotes, table.unpack(send, 1, send.n))
		end
		table.clear(waitingSends)
	end)
end

return Module
