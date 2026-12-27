--!strict

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")

--[[
	The starter job: one letter for each mailbox in the village (file 03, section
	6.1, and file 07). All times are in seconds.
]]
local Module = {}

-- The letters a player has with them.
export type Round = {
	TakenAt: number,
	-- The numbers of the houses that still wait for theirs, the lowest first.
	Left: { number },
}

-- What a player's save remembers of a job.
export type Memory = {
	n: number, -- how often they were paid for it
	back: number, -- when the board has it for them again, in Unix time
	-- When its pay comes, in Unix time, once the work is done. It is in the save
	-- so that somebody who leaves before that still gets it.
	due: number?,
	-- How much of the day's work is done, for a job that is paid piece by piece
	did: number?,
}

const JOB = Jobs.ById.starter
assert(JOB and JOB.Pay and JOB.MinSeconds, "the starter job has a pay and a shortest time")

Module.Pay = JOB.Pay[1]
Module.MinSeconds = JOB.MinSeconds

--[[
	All the letters, as somebody takes them at the board.
]]
function Module.take(now: number): Round
	local left = {}
	for house = 1, Jobs.Starter.Letters do
		table.insert(left, house)
	end
	return { TakenAt = now, Left = left }
end

--[[
	Posts the letter for a house. It answers false when there is none for it.
]]
function Module.post(round: Round, house: number): boolean
	local index = table.find(round.Left, house)
	if index == nil then
		return false
	end
	table.remove(round.Left, index)
	return true
end

--[[
	What to remember once all letters of a round are posted. The village is
	small, so a runner can be done before the shortest time of the job is over.
	They did it honestly, so the pay comes later and doesn't fall away.
]]
function Module.finish(memory: Memory?, round: Round): Memory
	return {
		n = if memory then memory.n else 0,
		back = if memory then memory.back else 0,
		due = round.TakenAt + Module.MinSeconds,
	}
end

--[[
	How long it takes until the pay comes, or nil when none is due.
]]
function Module.secondsToPay(memory: Memory?, now: number): number?
	local due = memory and memory.due
	return if due then math.max(due - now, 0) else nil
end

--[[
	Whether the board has the letters for a player.
]]
function Module.areBack(memory: Memory?, now: number): boolean
	return memory == nil or now >= memory.back
end

--[[
	What to remember once a player was paid. untilMorning is the time to the next
	in-game morning.
]]
function Module.paid(memory: Memory, now: number, untilMorning: number): Memory
	return { n = memory.n + 1, back = math.ceil(now + untilMorning) }
end

return Module
