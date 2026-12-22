--!strict

const Players = game:GetService("Players")

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeasonServerService = require("../../SystemPackage/SeasonServerService")

type Robot = {
	Body: Model,
	Humanoid: Humanoid,
	Root: BasePart,
	Tracks: { [string]: AnimationTrack },
	Playing: string,
}

const rgb = Color3.fromRGB

-- Roblox's own movements of an R15 body
const MOVES: { [string]: string } = {
	Idle = "rbxassetid://507766388",
	Walk = "rbxassetid://913402848",
	Swim = "rbxassetid://913384386",
	Tread = "rbxassetid://913389285",
	Sit = "rbxassetid://2506281703",
}
const COATS = {
	rgb(192, 72, 52),
	rgb(58, 104, 150),
	rgb(214, 164, 60),
	rgb(84, 130, 82),
	rgb(130, 92, 142),
	rgb(222, 222, 214),
	rgb(70, 74, 84),
}
const TROUSERS = rgb(52, 58, 72)
const SKIN = rgb(226, 182, 146)
const MOVE_HZ = 5
const WALK_SPEED = 12
-- Studs per second
const STILL_SPEED = 1

--[[
	The robots of the season test: they stand in for players who aren't there,
	and go along with the turn like one.
]]
local Module = {}

local robots: { Robot } = {}

local function newBody(number: number): Model
	local coat = COATS[(number - 1) % #COATS + 1]
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = SKIN
	description.TorsoColor = coat
	description.LeftArmColor = coat
	description.RightArmColor = coat
	description.LeftLegColor = TROUSERS
	description.RightLegColor = TROUSERS
	return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
end

local function add(number: number, home: CFrame)
	local body = newBody(number)
	body.Name = `Robot {number}`
	local humanoid = body:FindFirstChildOfClass("Humanoid")
	local root = body.PrimaryPart
	assert(humanoid and root, "A robot needs a body")
	humanoid.WalkSpeed = WALK_SPEED
	body:PivotTo(home * CFrame.new(4 * number, 0, 8))
	body:AddTag(SeasonServerService.RobotTag)
	body.Parent = workspace
	root:SetNetworkOwner(nil)

	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local tracks: { [string]: AnimationTrack } = {}
	for name, id in MOVES do
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local track = animator:LoadAnimation(animation)
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Movement
		tracks[name] = track
	end
	robots[number] =
		{ Body = body, Humanoid = humanoid, Root = root, Tracks = tracks, Playing = "" }
end

-- Makes robots beside home or takes some away, until there are this many.
function Module.setCount(count: number, home: CFrame)
	for number = #robots, count + 1, -1 do
		robots[number].Body:Destroy()
		robots[number] = nil
	end
	for number = #robots + 1, count do
		add(number, home)
	end
end

local function getMove(robot: Robot): string
	local isStill = robot.Root.AssemblyLinearVelocity.Magnitude < STILL_SPEED
	if robot.Humanoid.Sit then
		return "Sit"
	elseif robot.Humanoid:GetState() == Enum.HumanoidStateType.Swimming then
		return if isStill then "Tread" else "Swim"
	end
	return if isStill then "Idle" else "Walk"
end

local function animate()
	for _, robot in robots do
		local move = getMove(robot)
		if move ~= robot.Playing then
			local last = robot.Tracks[robot.Playing]
			if last then
				last:Stop(0.2)
			end
			robot.Tracks[move]:Play(0.2)
			robot.Playing = move
		end
	end
end

function Module.start()
	SchedulerSharedService:Every("SeasonTestRobots", MOVE_HZ, animate)
end

return Module
