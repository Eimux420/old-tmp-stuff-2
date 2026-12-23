--!strict

const DevToolsSharedService = require("./DevToolsSharedService")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)

export type Button = {
	-- The heading it stands under
	Group: string,
	Text: string,
	OnTap: () -> (),
}

export type Group = { Name: string, Buttons: { Button } }

--[[
	What stands on the test panel. A system adds its own from its Init, and the
	panel shows it from Start on. The groups stand in the order of their names,
	because the systems don't start in the same order every time.
]]
local Module = setmetatable({}, DevToolsSharedService)
Module.__index = Module

const groups: { Group } = {}
const lines: { () -> string } = {}

function Module:AddButton(button: Button)
	for _, group in groups do
		if group.Name == button.Group then
			table.insert(group.Buttons, button)
			return
		end
	end
	table.insert(groups, { Name = button.Group, Buttons = { button } })
	table.sort(groups, function(one, other)
		return one.Name < other.Name
	end)
end

--[[
	Adds a line of text at the top. The panel asks for it twice a second while
	it is open.
]]
function Module:AddLine(read: () -> string)
	table.insert(lines, read)
end

function Module:GetGroups(): { Group }
	return groups
end

function Module:GetLines(): { () -> string }
	return lines
end

-- Sends a test command to the server.
function Module:Send(command: string, args: string?)
	NetClientService:Fire("Dev", command, args)
end

return Module
