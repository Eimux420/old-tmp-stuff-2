--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

const NetRouter = require("./NetRouter")

--[[
	Makes every remote in Shared/Remotes, and runs each message from a client
	through NetRouter's checks before the system that owns the remote gets it.
	It loads before other systems, so they may use it in their Init.
]]
local Module = {}

const router = NetRouter.new(Remotes.List, function(player: Player, message: string)
	player:Kick(message)
end)
-- How to send each remote, to one player or to all.
const toPlayer: { [string]: (player: Player, ...any) -> () } = {}
const toEveryone: { [string]: (...any) -> () } = {}

local function checkServerRemote(name: string)
	local remote = Remotes.ByName[name]
	if remote == nil or remote.FromClient then
		error(`[Net] {name} is not a server remote in Shared/Remotes`, 3)
	end
end

local function makeEvent(remote: Remotes.Remote, folder: Folder)
	local name = remote.Name
	local function receive(player: Player, ...: any)
		router:Receive(player, name, os.clock(), ...)
	end
	if remote.Unreliable then
		local event = Instance.new("UnreliableRemoteEvent")
		event.Name = name
		event.OnServerEvent:Connect(receive)
		toPlayer[name] = function(player: Player, ...: any)
			event:FireClient(player, ...)
		end
		toEveryone[name] = function(...: any)
			event:FireAllClients(...)
		end
		event.Parent = folder
	else
		local event = Instance.new("RemoteEvent")
		event.Name = name
		event.OnServerEvent:Connect(receive)
		toPlayer[name] = function(player: Player, ...: any)
			event:FireClient(player, ...)
		end
		toEveryone[name] = function(...: any)
			event:FireAllClients(...)
		end
		event.Parent = folder
	end
end

--[[
	Sets the one function that gets a client remote's messages, as
	handler(player, ...). The arguments are already checked for kind and size;
	the handler still checks what only its system knows.
]]
function Module:On(name: string, handler: NetRouter.Handler)
	router:On(name, handler)
end

--[[
	Sends a server remote to one player.
]]
function Module:Send(name: string, player: Player, ...: any)
	checkServerRemote(name)
	toPlayer[name](player, ...)
end

--[[
	Sends a server remote to every player.
]]
function Module:SendAll(name: string, ...: any)
	checkServerRemote(name)
	toEveryone[name](...)
end

function Module:Init()
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	-- Server remotes are connected too, so a client that fires one is dropped
	-- by the router instead of filling Roblox's queue of unheard messages.
	for _, remote in Remotes.List do
		makeEvent(remote, folder)
	end
	-- Parented last, so clients get the folder with every remote in it.
	folder.Parent = ReplicatedStorage

	Players.PlayerRemoving:Connect(function(player: Player)
		router:Forget(player)
	end)
end

return Module
