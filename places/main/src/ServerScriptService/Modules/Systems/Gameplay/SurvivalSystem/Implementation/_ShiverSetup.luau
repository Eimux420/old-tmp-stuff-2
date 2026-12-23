--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const SurvivalSharedService = require("../SystemPackage/SurvivalSharedService")

--[[
	Makes everybody shiver who is cold, so their crew sees it too.
]]
local Module = {}

const SHIVERS: { [string]: number? } = { Shivering = 1.6, Frostnip = 2.6 } -- degrees
-- Two waves that don't fit together, so it never looks like a machine
const FAST, SLOW = 61, 23
-- The joints that shake. The hips stay, or the feet would slide.
const JOINTS = { "UpperTorso", "Head" }

-- Newer avatars have constraints for joints, and older ones motors.
local function findJoint(part: Instance): (AnimationConstraint | Motor6D)?
	return part:FindFirstChildWhichIsA("AnimationConstraint")
		or part:FindFirstChildWhichIsA("Motor6D")
end

-- After the animations have set the joints, and before they are used
local function shiver(character: Model, degrees: number)
	local now = os.clock()
	local angle = math.rad(degrees) * math.sin(now * FAST) * (0.6 + 0.4 * math.sin(now * SLOW))
	for _, name in JOINTS do
		local part = character:FindFirstChild(name)
		local joint = if part then findJoint(part) else nil
		if joint then
			joint.Transform *= CFrame.Angles(0, angle, angle / 2)
		end
	end
end

function Module:Start()
	RunService.PreSimulation:Connect(function()
		for _, player in Players:GetPlayers() do
			local stage = player:GetAttribute(SurvivalSharedService.StageAttribute)
			local degrees = if typeof(stage) == "string" then SHIVERS[stage] else nil
			if degrees and player.Character then
				shiver(player.Character, degrees)
			end
		end
	end)
end

return Module
