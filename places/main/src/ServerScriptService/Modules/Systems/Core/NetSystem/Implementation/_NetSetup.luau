--!strict

const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

const NetSharedService = require("../SystemPackage/NetSharedService")

--[[
	Gives Net the game's remotes, on the server and on each client. Its
	LoaderPriority, 200, runs its Init before every other: NetServerService's
	Init makes the remotes from the list, and other systems use Net in theirs.
]]
local Module = {}

function Module:Init()
	NetSharedService:Configure(Remotes.List)
end

return Module
