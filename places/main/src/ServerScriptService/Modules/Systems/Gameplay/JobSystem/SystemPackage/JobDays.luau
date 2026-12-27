--!strict

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)

const JobSharedService = require("./JobSharedService")
const LettersRules = require("./LettersRules")

type Memory = LettersRules.Memory

--[[
	When a job of the board is there again for a player: in the next in-game morning.

	The save has that in Unix time, for another server. The moment on this server's own
	clock counts too, because the clock can jump ahead. Whoever keeps a player's jobs
	keeps that moment, as morning.
]]
local Module = {}

--[[
	The next morning on this server's clock, and the seconds until then.
]]
function Module.nextMorning(): (number, number)
	local moment = ClockSharedService:GetMoment()
	local morning = ClockRules.nextTime(moment, JobSharedService.Morning)
	return morning, ClockRules.secondsBetween(moment, morning)
end

--[[
	Whether the board has the job. now is a Unix time.
]]
function Module.areBack(memory: Memory?, morning: number?, now: number): boolean
	return LettersRules.areBack(memory, now)
		or (morning ~= nil and ClockSharedService:GetMoment() >= morning)
end

--[[
	The moment on this server's clock when the board has the job again. On another server
	than the one that paid it can be another hour than the morning.
]]
function Module.whenBack(memory: Memory?, morning: number?, now: number): number
	local wait = if memory then memory.back - now else 0
	return morning or ClockRules.after(ClockSharedService:GetMoment(), wait)
end

--[[
	What the clock shows at a moment, such as "07:00".
]]
function Module.hourAt(moment: number): string
	local reading = ClockRules.read(moment)
	return string.format("%02d:%02d", reading.Hour, reading.Minute)
end

return Module
