--!strict

-- A failing loop is reported at most once in this many seconds.
const REPORT_EVERY = 10

type Loop = {
	Name: string,
	Interval: number,
	Elapsed: number,
	-- Typed to return anything, so pcall gives back the error.
	Step: (dt: number) -> ...any,
	Failures: number,
	LastReport: number,
}

local Module = {}
Module.__index = Module

export type Scheduler = typeof(setmetatable(
	{} :: {
		Loops: { Loop },
	},
	Module
))

local function failureText(name: string, failures: number, problem: unknown): string
	if failures == 1 then
		return `[Scheduler] {name} failed: {problem}`
	end
	return `[Scheduler] {name} failed {failures} times since its last report, last with: {problem}`
end

--[[
	A list of loops that each run at their own rate. Callers pass the frame
	time to Tick, so one scheduler works with any clock.
]]
function Module.new(): Scheduler
	return setmetatable({ Loops = {} }, Module)
end

--[[
	Adds a loop that runs step about hz times a second. step gets the seconds
	since the loop last ran. A name used twice, or a rate that is not above 0,
	is a coder's mistake and errors.
]]
function Module.Every(self: Scheduler, name: string, hz: number, step: (dt: number) -> ())
	for _, loop in self.Loops do
		if loop.Name == name then
			error(`[Scheduler] a loop named {name} already exists`, 2)
		end
	end
	if not (hz > 0) then
		error(`[Scheduler] {name} needs a rate above 0 per second, not {hz}`, 2)
	end
	table.insert(self.Loops, {
		Name = name,
		Interval = 1 / hz,
		Elapsed = 0,
		Step = step,
		Failures = 0,
		LastReport = -math.huge,
	})
end

--[[
	Moves every loop on by dt seconds and runs the ones that are due. A loop
	that errors is reported through report, at most once every 10 seconds.
]]
function Module.Tick(self: Scheduler, dt: number, now: number, report: (message: string) -> ())
	for _, loop in self.Loops do
		loop.Elapsed += dt
		if loop.Elapsed < loop.Interval then
			continue
		end
		local elapsed = loop.Elapsed
		loop.Elapsed = 0
		debug.profilebegin(loop.Name)
		local ok, problem = pcall(loop.Step, elapsed)
		debug.profileend()
		if ok then
			continue
		end
		loop.Failures += 1
		if now - loop.LastReport >= REPORT_EVERY then
			report(failureText(loop.Name, loop.Failures, problem))
			loop.Failures = 0
			loop.LastReport = now
		end
	end
end

return Module
