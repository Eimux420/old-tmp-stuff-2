--!strict

const Players = game:GetService("Players")

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeasonGround = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonGround"
)
const SoundClientService = require("../SystemPackage/SoundClientService")
const StepRules = require("./StepRules")

--[[
	The steps of every player near this one: in snow, on wood, and on anything
	hard. They take the place of Roblox's own sound of running, which is the same
	on every ground.
]]
local Module = {}

const LOOKS_A_SECOND = 20
-- How far under the feet the ground may be, in studs
const GAP = 1
-- Steps differ by this much, up and down.
const PITCH = 0.08
const ROBLOX_STEPS = "Running"

-- Studs since the last step
const walked: { [Player]: number? } = {}
const own = RaycastParams.new()
own.RespectCanCollide = true

-- Roblox makes the sound again with every new body.
local function hush(body: BasePart)
	local sound = body:FindFirstChild(ROBLOX_STEPS)
	if sound and sound:IsA("Sound") and sound.Volume > 0 then
		sound.Volume = 0
	elseif sound and sound:IsA("AudioPlayer") and sound.Volume > 0 then
		sound.Volume = 0
	end
end

-- Nothing under the feet makes no sound.
local function step(character: Model, humanoid: Humanoid, body: BasePart, speed: number)
	own.FilterDescendantsInstances = { character }
	local down = humanoid.HipHeight + body.Size.Y / 2 + GAP
	local hit = workspace:Raycast(body.Position, Vector3.new(0, -down, 0), own)
	if hit then
		SoundClientService:Play(StepRules.soundOn(hit.Material, SeasonGround.getSurface(hit)), {
			At = hit.Position,
			Pitch = 1 + PITCH * (2 * math.random() - 1),
			Volume = StepRules.volume(speed),
		})
	end
end

local function follow(player: Player, dt: number)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local body = if humanoid then humanoid.RootPart else nil
	if not (character and humanoid and body) then
		return
	end
	hush(body)
	local flat = body.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local speed = flat.Magnitude
	if humanoid.Sit or not StepRules.isWalking(speed) then
		walked[player] = nil
		return
	end
	local studs = (walked[player] or 0) + speed * dt
	local stride = StepRules.stride(speed)
	if studs >= stride then
		studs %= stride
		step(character, humanoid, body, speed)
	end
	walked[player] = studs
end

function Module:Init()
	Players.PlayerRemoving:Connect(function(player: Player)
		walked[player] = nil
	end)
	SchedulerSharedService:Every("StepSounds", LOOKS_A_SECOND, function(dt: number)
		for _, player in Players:GetPlayers() do
			follow(player, dt)
		end
	end)
end

return Module
