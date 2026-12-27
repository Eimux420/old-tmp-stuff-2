--!strict

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")

const LettersRules = require("./LettersRules")

type Memory = LettersRules.Memory

--[[
	The logs for Mirja's shop: so many a day, and each one is paid as soon as it lies on
	her rack (docs/specs/firewood-job.md).
]]
local Module = {}

Module.Count = Jobs.Logs.Count
Module.Pay = Jobs.Logs.PayEach

-- The job while somebody does it. It goes on when a new morning comes.
export type Round = {
	-- How many logs they brought to the rack
	Brought: number,
}

--[[
	How many logs of this day a player has brought, by their save. isBack says whether
	the board has new ones for them.
]]
function Module.brought(memory: Memory?, isBack: boolean): number
	return if memory and not isBack then math.min(memory.did or 0, Module.Count) else 0
end

--[[
	What to remember with one more log on the rack, which also counts in the round. back is
	when the board has new logs, in Unix time.
]]
function Module.bring(memory: Memory?, round: Round, back: number): Memory
	round.Brought += 1
	local before = if memory then memory.n else 0
	return {
		n = if Module.isDone(round) then before + 1 else before,
		back = back,
		did = round.Brought,
	}
end

function Module.isDone(round: Round): boolean
	return round.Brought >= Module.Count
end

--[[
	Which of the two places has a yellow mark for somebody with this job. loaded is how many
	logs are in hands or on a van. Whoever carries one has no hand free for the next.
]]
function Module.marks(
	brought: number,
	loaded: number,
	isCarrying: boolean
): { Pile: boolean, Rack: boolean }
	local isOn = brought < Module.Count
	return {
		Pile = isOn and not isCarrying and brought + loaded < Module.Count,
		Rack = isOn and loaded > 0,
	}
end

return Module
