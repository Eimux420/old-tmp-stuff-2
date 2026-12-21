--!strict

const RunService = game:GetService("RunService")

const Scheduler = require("./Scheduler")

--[[
	Runs every repeating loop in the game from one Heartbeat on each side, so a
	system adds a loop instead of connecting its own.
]]
local Module = {}
Module.__index = Module

const scheduler = Scheduler.new()

--[[
	Runs step about hz times a second, with the seconds since it last ran, from
	any system's Init or Start. Loops run in the order they were added, each
	named in the MicroProfiler. A name used twice, or a rate that is not above
	0, errors.
]]
function Module:Every(name: string, hz: number, step: (dt: number) -> ())
	scheduler:Every(name, hz, step)
end

function Module:Start()
	RunService.Heartbeat:Connect(function(dt: number)
		scheduler:Tick(dt, os.clock(), warn)
	end)
end

return Module
