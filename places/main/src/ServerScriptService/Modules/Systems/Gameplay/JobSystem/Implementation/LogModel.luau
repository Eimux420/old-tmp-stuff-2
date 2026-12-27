--!strict

const Logs =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Logs")

--[[
	The log that somebody carries: a block that nobody sees, because a round one would roll
	down the road, and the look of a log on it.
]]
local Module = {}

-- In front of the belly, with a hand at each end
const HOLD = CFrame.new(0, -0.6, -1.5)
-- Along the van, where two of them have room behind each other
const LIES = CFrame.Angles(0, math.pi / 2, 0)
-- How thick the block is, as a share of the log
const THICK = 0.9

--[[
	A new one that is in no world yet. It lies along X.
]]
function Module.new(): Model
	local log = Instance.new("Model")
	log.Name = "Log"
	local core = Instance.new("Part")
	core.Name = "Core"
	core.Size = Vector3.new(Logs.Length, THICK * Logs.Width, THICK * Logs.Width)
	core.Transparency = 1
	core.CanTouch = false
	core.Parent = log
	log.PrimaryPart = core
	for _, part in Logs.newBuilder()(log, core.CFrame) do
		part.Anchored = false
		part.CanCollide = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = core
		weld.Part1 = part
		weld.Parent = part
	end
	log:SetAttribute("Hold", HOLD)
	log:SetAttribute("Lies", LIES)
	return log
end

return Module
