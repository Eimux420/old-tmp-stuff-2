--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const RunService = game:GetService("RunService")

const NetArgs = require("./NetArgs")
const NetClientRouter = require("./NetClientRouter")
const NetSharedService = require("./NetSharedService")

-- Seconds before a warning that the server's Remotes folder has not come.
const SLOW_FOLDER = 30

--[[
	Sends client remotes and listens to server remotes, through a
	NetClientRouter that holds each remote's limit and what waits for it. It
	finds the server's remotes in the background, so it never holds up the
	Module Loader. A send over its remote's limit is dropped here, as the
	server would drop it, so the game's own client never comes near the kick
	rule.
]]
local Module = setmetatable({}, NetSharedService)
Module.__index = Module

local router: NetClientRouter.NetClientRouter? = nil

-- The router, made on first use, after a setup has given Net the remote list
-- in its Init.
local function routerOf(): NetClientRouter.NetClientRouter
	local current = router
	if current then
		return current
	end
	local newRouter = NetClientRouter.new(NetSharedService:GetRemotes())
	router = newRouter
	return newRouter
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
	if not routerOf():Send(name, os.clock(), ...) and RunService:IsStudio() then
		warn(`[Net] {name} was sent more often than its limit, so a send was dropped`)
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
	return routerOf():Listen(name, handler)
end

-- Hands the router a remote's event once it has come.
local function arrive(current: NetClientRouter.NetClientRouter, name: string, found: Instance)
	if not (found:IsA("RemoteEvent") or found:IsA("UnreliableRemoteEvent")) then
		return
	end
	-- Both kinds have the same OnClientEvent and FireServer, but the type
	-- checker knows no type they share.
	local event = found :: RemoteEvent
	current:Arrive(name, {
		Connect = function(handler: NetClientRouter.Handler)
			event.OnClientEvent:Connect(handler)
		end,
		Fire = function(...: any)
			event:FireServer(...)
		end,
	}, os.clock())
end

function Module:Start()
	local current = routerOf()
	local remotes = self:GetRemotes()
	task.spawn(function()
		local folder = waitForFolder()
		-- A remote can reach this client after its folder, so each one is
		-- waited for on its own.
		for _, remote in remotes do
			task.spawn(function()
				arrive(current, remote.Name, folder:WaitForChild(remote.Name))
			end)
		end
	end)
end

return Module
