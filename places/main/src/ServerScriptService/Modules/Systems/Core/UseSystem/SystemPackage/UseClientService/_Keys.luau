--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const StateRules = require("../StateRules")

--[[
	The keys and gamepad buttons of a player on foot, as Input Action System
	contexts (file 04, section 10.1), and the one place that says in which state
	the keys of any system work.
]]
local Module = {}

export type Actions = {
	Use: InputAction,
	-- Held on a keyboard.
	Run: InputAction,
	-- Switched on and off on a gamepad.
	RunOn: InputAction,
}

type Entry = { Context: InputContext, States: { StateRules.State } }

const Key = Enum.KeyCode

const entries: { Entry } = {}
local state: StateRules.State = "Down"
local actions: Actions? = nil

local function newContext(name: string, priority: number): InputContext
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = priority
	context.Enabled = false
	context.Parent = ReplicatedStorage
	return context
end

local function newButton(context: InputContext, name: string, keys: { Enum.KeyCode }): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	return action
end

local function setEnabled(entry: Entry)
	entry.Context.Enabled = table.find(entry.States, state) ~= nil
end

local function add(context: InputContext, states: { StateRules.State })
	local entry = { Context = context, States = states }
	table.insert(entries, entry)
	setEnabled(entry)
end

--[[
	Lets the keys of a context work in these states, and only then.
]]
function Module:Add(context: InputContext, states: { StateRules.State })
	add(context, states)
end

--[[
	Turns on the keys for what the player is doing now.
]]
function Module:SetState(newState: StateRules.State)
	state = newState
	for _, entry in entries do
		setEnabled(entry)
	end
end

--[[
	Lets go of every key and button. Off and on does that.
]]
function Module:LetGo()
	for _, entry in entries do
		if entry.Context.Enabled then
			entry.Context.Enabled = false
			entry.Context.Enabled = true
		end
	end
end

--[[
	The actions, made when they are first asked for.
]]
function Module:Actions(): Actions
	local current = actions
	if current then
		return current
	end
	local using, running = newContext("Using", 500), newContext("Running", 1000)
	-- Shift would also switch Roblox's mouse lock.
	running.Sink = true
	local new: Actions = {
		Use = newButton(using, "Use", { Key.E, Key.ButtonX }),
		Run = newButton(running, "Run", { Key.LeftShift, Key.RightShift }),
		RunOn = newButton(running, "RunOn", { Key.ButtonL3 }),
	}
	actions = new
	add(using, { "Walking", "Carrying" })
	-- Work mode and reading stop the running, but Shift stays ours.
	add(running, { "Walking", "Carrying", "Bolting", "Reading" })
	return new
end

return Module
