--!strict

--[[
	Checks that the shared data hangs together, and writes the one line Output
	shows when a server starts in Studio. The specs check the data far more
	closely; this line shows at a glance that it all loaded.
]]

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")

export type Data = {
	Types: { [string]: Parts.PartType },
	Slots: { [string]: Parts.Slot },
	Remotes: { Remotes.Remote },
	Items: { Prices.Item },
	Jobs: { Jobs.Job },
}

const PREFIX = "[Cold Start]"

local Module = {}

-- The first thing wrong with the data, or nil when nothing is.
local function findProblem(data: Data): string?
	for id, slot in data.Slots do
		local factory = slot.Factory
		if factory then
			local partType = data.Types[factory]
			if not partType then
				return `slot {id} names part type {factory}, but there is no such part type`
			end
			if not table.find(partType.Slots, id) then
				return `slot {id} names part type {factory}, which does not fit it`
			end
		end
		for _, needed in slot.FitFirst do
			if not data.Slots[needed] then
				return `slot {id} needs {needed} fitted first, but there is no such slot`
			end
		end
	end
	for id, partType in data.Types do
		for _, slotId in partType.Slots do
			if not data.Slots[slotId] then
				return `part type {id} fits slot {slotId}, but there is no such slot`
			end
		end
	end
	for _, item in data.Items do
		if not (item.Price > 0) then
			return `{item.Id} costs {item.Price} D`
		end
	end
	local names: { [string]: boolean } = {}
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
function Module.line(data: Data): (boolean, string)
	local problem = findProblem(data)
	if problem then
		return false, `{PREFIX} Data problem: {problem}`
	end

	local kettuParts, bolts, upgrades = 0, 0, 0
	for _, slot in data.Slots do
		local factory = slot.Factory
		if slot.Number and factory then
			kettuParts += 1
			for _, group in data.Types[factory].Bolts do
				bolts += group.Count
			end
		end
	end
	for _, partType in data.Types do
		if partType.Upgrade then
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
