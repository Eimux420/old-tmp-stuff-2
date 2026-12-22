--!strict

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

export type Walker = {
	Humanoid: Humanoid,
	-- They walk or swim around here, up to this many studs away.
	Home: Vector3,
	Reach: number,
}

const STEP_HZ = 0.5

--[[
	Lets players and robots walk and swim about by themselves while the season
	test runs.
]]
local Module = {}

local walkers: { Walker } = {}

function Module.set(new: { Walker })
	walkers = new
end

-- Everybody stands still from now on.
function Module.stop()
	for _, walker in walkers do
		local root = walker.Humanoid.RootPart
		if root then
			walker.Humanoid:MoveTo(root.Position)
		end
	end
	walkers = {}
end

local function step()
	for _, walker in walkers do
		local turn = math.random() * 2 * math.pi
		local reach = walker.Reach * math.sqrt(math.random())
		walker.Humanoid:MoveTo(
			walker.Home + Vector3.new(math.cos(turn) * reach, 0, math.sin(turn) * reach)
		)
	end
end

function Module.start()
	SchedulerSharedService:Every("SeasonTestWalkers", STEP_HZ, step)
end

return Module
