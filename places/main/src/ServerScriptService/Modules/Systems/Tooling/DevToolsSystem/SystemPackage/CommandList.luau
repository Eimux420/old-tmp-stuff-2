--!strict

export type Handler = (player: Player, args: string?) -> ()

type Entry = { Handler: Handler, IsForAnybody: boolean }

--[[
	Which system owns which test command. A command does something only for a
	developer, unless its system says that it is for anybody.
]]
local CommandList = {}
CommandList.__index = CommandList

export type CommandList = typeof(setmetatable(
	{} :: {
		_isDeveloper: (player: Player) -> boolean,
		_entries: { [string]: Entry },
	},
	CommandList
))

function CommandList.new(isDeveloper: (player: Player) -> boolean): CommandList
	return setmetatable({ _isDeveloper = isDeveloper, _entries = {} }, CommandList)
end

local function add(self: CommandList, command: string, entry: Entry)
	assert(self._entries[command] == nil, `the test command {command} has an owner already`)
	self._entries[command] = entry
end

function CommandList.On(self: CommandList, command: string, handler: Handler)
	add(self, command, { Handler = handler, IsForAnybody = false })
end

function CommandList.OnFromAnybody(self: CommandList, command: string, handler: Handler)
	add(self, command, { Handler = handler, IsForAnybody = true })
end

function CommandList.Receive(self: CommandList, player: Player, command: string, args: string?)
	local entry = self._entries[command]
	if entry and (entry.IsForAnybody or self._isDeveloper(player)) then
		entry.Handler(player, args)
	end
end

return CommandList
