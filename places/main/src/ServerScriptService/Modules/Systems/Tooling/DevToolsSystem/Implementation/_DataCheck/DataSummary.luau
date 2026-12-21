--!strict

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const NetTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetTypes")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

--[[
	Checks that the shared data hangs together, and writes the one line Output
	shows when a server starts in Studio. The specs check the data far more
	closely; this line shows at a glance that it all loaded.
]]

export type Data = {
	Types: { Parts.PartType },
	Slots: { Parts.Slot },
	Remotes: { NetTypes.Remote },
	Items: { Prices.Item },
	Jobs: { Jobs.Job },
}

type Indexes = {
	Types: { [string]: Parts.PartType? },
	Slots: { [string]: Parts.Slot? },
}

const PREFIX = "[Cold Start]"

local Module = {}

local function indexesOf(data: Data): Indexes
	local types: { [string]: Parts.PartType? } = {}
	for _, partType in data.Types do
		types[partType.Id] = partType
	end
	local slots: { [string]: Parts.Slot? } = {}
	for _, slot in data.Slots do
		slots[slot.Id] = slot
	end
	return { Types = types, Slots = slots }
end

-- The first thing wrong with the data, or nil when nothing is.
local function findProblem(data: Data, indexes: Indexes): string?
	for _, slot in data.Slots do
		local factory = slot.Factory
		local partType = if factory then indexes.Types[factory] else nil
		if factory and partType == nil then
			return `slot {slot.Id} names part type {factory}, which does not exist`
		end
		if factory and partType and not table.find(partType.Slots, slot.Id) then
			return `slot {slot.Id} names part type {factory}, which does not fit it`
		end
		for _, needed in slot.FitFirst do
			if indexes.Slots[needed] == nil then
				return `slot {slot.Id} needs {needed} fitted first, which is not a slot`
			end
		end
	end
	for _, partType in data.Types do
		for _, slotId in partType.Slots do
			if indexes.Slots[slotId] == nil then
				return `part type {partType.Id} fits slot {slotId}, which is not a slot`
			end
		end
	end
	for _, item in data.Items do
		if not (item.Price > 0) then
			return `{item.Id} costs {item.Price} D`
		end
	end
	local names: { [string]: boolean? } = {}
	for _, remote in data.Remotes do
		if names[remote.Name] then
			return `two remotes are named {remote.Name}`
		end
		names[remote.Name] = true
	end
	return nil
end

--[[
	Returns whether the data is sound, and the line to show: what it holds when
	it is, or the first problem when it is not.
]]
function Module.summarize(data: Data): (boolean, string)
	local indexes = indexesOf(data)
	local problem = findProblem(data, indexes)
	if problem then
		return false, `{PREFIX} Data problem: {problem}`
	end

	local kettuParts, bolts, upgrades = 0, 0, 0
	for _, slot in data.Slots do
		local factory = slot.Factory
		local partType = if factory then indexes.Types[factory] else nil
		if slot.Number and partType then
			kettuParts += 1
			for _, group in partType.Bolts do
				bolts += group.Count
			end
		end
	end
	for _, partType in data.Types do
		if partType.IsUpgrade then
			upgrades += 1
		end
	end

	local counts = {
		`{kettuParts} Kettu parts`,
		`{bolts} bolts`,
		`{upgrades} upgrades`,
		`{#data.Remotes} remotes`,
		`{#data.Items} prices`,
		`{#data.Jobs} jobs`,
	}
	return true, `{PREFIX} Data OK: {table.concat(counts, ", ")}`
end

return Module
