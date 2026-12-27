--!strict

const CommandList = require("./CommandList")
const DevToolsSharedService = require("./DevToolsSharedService")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)

--[[
	Hands each test command from the Dev remote to the system that owns it.
]]
local Module = setmetatable({}, DevToolsSharedService)
Module.__index = Module

const commands = CommandList.new(function(player: Player)
	return DevToolsSharedService:IsDeveloper(player)
end)

--[[
	Runs handler when a developer sends this command. Its args are any text of
	up to the remote's length, so the handler checks them.
]]
function Module:On(command: string, handler: CommandList.Handler)
	commands:On(command, handler)
end

--[[
	The same for a command that every player's device may send, such as a
	report. The handler decides what it lets them do.
]]
function Module:OnFromAnybody(command: string, handler: CommandList.Handler)
	commands:OnFromAnybody(command, handler)
end

function Module:Init()
	NetServerService:On("Dev", function(player: Player, command: any, args: any)
		commands:Receive(player, command, args)
	end)
end

return Module
