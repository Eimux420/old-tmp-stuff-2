--!strict

-- A failing loop is reported at most once in this many seconds.
const REPORT_EVERY = 10

-- Each new loop starts this far round its interval from the one before, so
-- loops of the same rate run on different frames. It is the golden ratio,
-- which keeps any number of loops well apart.
const SPREAD = 0.618034

const STILL_RUNNING = "its last step has not finished, so it was skipped. "
	.. "A step must not yield: put waits in task.spawn"

type Loop = {
	Name: string,
	Interval: number,
	-- Seconds until the loop is due. Time past due carries over to the next
	-- run, so the loop keeps its rate whatever the frame time.
	Due: number,
	SinceRun: number,
	-- Typed to return anything, so pcall gives back the error.
	Step: (dt: number) -> ...any,
	IsRunning: boolean,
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
	return `[Scheduler] {name} failed {failures} times since its last report, `
		.. `last with: {problem}`
end

local function fail(loop: Loop, problem: unknown, now: number, report: (message: string) -> ())
	loop.Failures += 1
	if now - loop.LastReport >= REPORT_EVERY then
		report(failureText(loop.Name, loop.Failures, problem))
		loop.Failures = 0
		loop.LastReport = now
	end
end

--[[
	A list of loops that each run at their own rate. Callers pass the frame
	time to Tick, so one scheduler works with any clock.
]]
function Module.new(): Scheduler
	return setmetatable({ Loops = {} }, Module)
end

--[[
	Adds a loop that runs step hz times a second, at most once a frame. step
	gets the seconds since the loop last ran, and must not yield: a step that
	waits puts the wait in task.spawn. A name used twice, or a rate that is
	not above 0, is a coder's mistake and errors.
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
	local interval = 1 / hz
	local spread = (#self.Loops * SPREAD) % 1
	table.insert(self.Loops, {
		Name = name,
		Interval = interval,
		Due = interval * (1 - spread),
		SinceRun = 0,
		Step = step,
		IsRunning = false,
		Failures = 0,
		LastReport = -math.huge,
	})
end

--[[
	Moves every loop on by dt seconds and runs the ones that are due. A loop
	that errors, or whose last step is still running, is reported through
	report, at most once every 10 seconds.
]]
function Module.Tick(self: Scheduler, dt: number, now: number, report: (message: string) -> ())
	for _, loop in self.Loops do
		loop.SinceRun += dt
		loop.Due -= dt
		if loop.Due > 0 then
			continue
		end
		loop.Due += loop.Interval
		if loop.Due <= 0 then
			-- More than a whole interval late, after a long frame: the loop
			-- runs once and starts its rhythm again.
			loop.Due = loop.Interval
		end
		if loop.IsRunning then
			fail(loop, STILL_RUNNING, now, report)
			continue
		end
		local sinceRun = loop.SinceRun
		loop.SinceRun = 0
		loop.IsRunning = true
		debug.profilebegin(loop.Name)
		local ok, problem = pcall(loop.Step, sinceRun)
		debug.profileend()
		loop.IsRunning = false
		if not ok then
			fail(loop, problem, now, report)
		end
	end
end

return Module
