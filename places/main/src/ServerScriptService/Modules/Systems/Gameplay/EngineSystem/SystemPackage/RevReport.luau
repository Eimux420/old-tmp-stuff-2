--!strict

-- The driver's device tells how fast the engine turns this often, a second. The
-- server passes it on in steps of the same length.
const REPORTS_A_SECOND = 10
-- The same number again only after this many seconds, in case a report got lost
const REPEAT_SECONDS = 0.5
-- After this much silence the server guesses again.
const LONGEST_SILENCE = 1.5
-- Nobody hears a smaller change, in rpm.
const LEAST_CHANGE = 25

--[[
	How fast an engine turns, as its driver's device told it. Reports can get lost
	on the way, and then the last one counts for a while. Times are of os.clock.
]]
local Module = {}

export type Report = { Rpm: number, At: number }

Module.PerSecond = REPORTS_A_SECOND

-- Whether the driver's device has something new to tell since the last report.
function Module.isDue(last: Report?, rpm: number, now: number): boolean
	return last == nil
		or math.abs(rpm - last.Rpm) >= LEAST_CHANGE
		or now - last.At >= REPEAT_SECONDS
end

-- The rpm of a report, or nil when there is none or it is too old.
function Module.read(report: Report?, now: number): number?
	if report == nil or now - report.At > LONGEST_SILENCE then
		return nil
	end
	return report.Rpm
end

return Module
