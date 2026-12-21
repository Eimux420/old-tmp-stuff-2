--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const NetRouter = require("./NetRouter")
const NetSharedService = require("./NetSharedService")
const NetTypes = require("./NetTypes")

--[[
	Makes every remote in the list a setup gave NetSharedService, and runs each
	message from a client through NetRouter's checks before the system that
	owns the remote gets it. Its LoaderPriority, 100, runs its Init before
	other systems' Init, so they may call On in theirs.
]]
local Module = setmetatable({}, NetSharedService)
Module.__index = Module

local router: NetRouter.NetRouter? = nil
-- Each server remote's event, by name.
const events: { [string]: RemoteEvent? } = {}

local function makeEvent(newRouter: NetRouter.NetRouter, remote: NetTypes.Remote, folder: Folder)
	local name = remote.Name
	local className = if remote.IsUnreliable then "UnreliableRemoteEvent" else "RemoteEvent"
	-- Both kinds of remote event have the same OnServerEvent, FireClient and
	-- FireAllClients, but the type checker knows no type they share, so an
	-- unreliable one is typed as a RemoteEvent too.
	local event = Instance.new(className) :: RemoteEvent
	event.Name = name
	-- Server remotes are connected too, so the router counts a client that
	-- fires one, instead of Roblox keeping its messages for a listener.
	event.OnServerEvent:Connect(function(player: Player, ...: unknown)
		-- A message can come in after its player has left.
		if player.Parent ~= nil then
			newRouter:Receive(player, name, os.clock(), ...)
		end
	end)
	if not remote.IsFromClient then
		events[name] = event
	end
	event.Parent = folder
end

-- A server remote's event. Level 3 is the system that is sending.
local function eventOf(name: string): RemoteEvent
	local event = events[name]
	if event == nil then
		error(`[Net] {name} is not a server remote, or Net has not made the remotes yet`, 3)
	end
	return event
end

--[[
	Sets the one function that gets a client remote's messages, as
	handler(player, ...). The arguments are already checked for kind and size;
	the handler still checks what only its system knows.
]]
function Module:On(name: string, handler: NetRouter.Handler)
	local current = router
	if current == nil then
		error("[Net] NetServerService:On works from Init on, after Net's own Init", 2)
	end
	current:On(name, handler)
end

--[[
	Sends a server remote to one player.
]]
function Module:Send(name: string, player: Player, ...: any)
	eventOf(name):FireClient(player, ...)
end

--[[
	Sends a server remote to every player.
]]
function Module:SendAll(name: string, ...: any)
	eventOf(name):FireAllClients(...)
end

function Module:Init()
	local newRouter = NetRouter.new(self:GetRemotes(), function(player: Player, message: string)
		player:Kick(message)
	end)
	router = newRouter
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for _, remote in self:GetRemotes() do
		makeEvent(newRouter, remote, folder)
	end
	-- Parented last, so the remotes reach clients with their folder.
	folder.Parent = ReplicatedStorage

	Players.PlayerRemoving:Connect(function(player: Player)
		newRouter:Forget(player)
	end)
end

return Module
