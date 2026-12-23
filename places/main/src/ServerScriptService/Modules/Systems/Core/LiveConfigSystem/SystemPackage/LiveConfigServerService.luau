--!strict

const LiveValues = require("@game/ServerScriptService/Modules/Shared/Data/LiveValues")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

const LiveValueRules = require("./LiveValueRules")

type Value = boolean | number

-- What this needs of Roblox's ConfigSnapshot
export type Snapshot = {
	GetValue: (self: any, key: string) -> any,
	Refresh: (self: any) -> (),
	UpdateAvailable: { Connect: (self: any, () -> ()) -> any },
}

--[[
	The settings that can change while the game runs. Shared/Data/LiveValues has
	the list. Ask for one every time you need it, and don't keep it:

		local percent = LiveConfigServerService:GetNumber("ColdPercent")
]]
local Module = {
	-- A setting has another value than before: its name.
	Changed = Signal.new() :: Signal.Signal<string>,
}

-- Seconds until a server asks again that could not read the page.
const ASK_AGAIN = 30

const values: { [string]: Value? } = {}

local function find(name: string): Value
	local spec: LiveValues.LiveValue? = LiveValues[name]
	assert(spec, `there is no live setting {name}`)
	local value = values[name]
	return if value == nil then spec.Default else value
end

local function set(name: string, value: Value)
	local before = find(name)
	values[name] = value
	if value ~= before then
		Module.Changed:Fire(name)
	end
end

local function readAll(snapshot: Snapshot)
	for name, spec in LiveValues do
		local value, problem = LiveValueRules.read(spec, snapshot:GetValue(name))
		if problem then
			warn(`[Live] {name} is not used: {problem}`)
		end
		set(name, value)
	end
end

--[[
	A setting that is a number.
]]
function Module:GetNumber(name: string): number
	local value = find(name)
	assert(typeof(value) == "number", `{name} is no number`)
	return value
end

--[[
	A setting that is on or off.
]]
function Module:IsOn(name: string): boolean
	local value = find(name)
	assert(typeof(value) == "boolean", `{name} is not on or off`)
	return value
end

--[[
	Changes a setting on this server only, to try it in Studio.
]]
function Module:Try(name: string, value: Value)
	set(name, value)
end

--[[
	Reads the page, and again after every change of it. It waits for the page,
	and asks until it is there.
]]
function Module:FollowAsync(getSnapshotAsync: () -> Snapshot)
	local isThere, snapshot = pcall(getSnapshotAsync)
	while not isThere do
		warn(`[Live] The settings did not come, so the usual ones count: {snapshot}`)
		task.wait(ASK_AGAIN)
		isThere, snapshot = pcall(getSnapshotAsync)
	end
	snapshot.UpdateAvailable:Connect(function()
		snapshot:Refresh()
		readAll(snapshot)
	end)
	readAll(snapshot)
end

return Module
