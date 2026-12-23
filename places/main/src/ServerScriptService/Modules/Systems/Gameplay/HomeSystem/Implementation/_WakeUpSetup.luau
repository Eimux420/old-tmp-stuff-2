--!strict

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)

--[[
	Whoever faints wakes up at home beside the stove. What they held lies beside
	them, and nobody sends a bill.
]]
local Module = {}

-- Seconds until the player's screen is white, so that nobody sees the jump
const WHITE = 2.5
-- The longest that the farm may take to reach the player's device
const PATIENCE = 5
-- Studs from the stove's middle, towards the middle of the room
const FROM_STOVE = 4.5
const STANDING = 3

-- Beside the stove, looking at it
local function wakingPlace(farmId: string): CFrame?
	local house = FarmServerService:Find(farmId, "House")
	local stove = FarmServerService:Find(farmId, "Stove")
	local floor = if house then house.PrimaryPart else nil
	if stove == nil or floor == nil then
		return nil
	end
	local up = Vector3.yAxis * (floor.Size.Y / 2 + STANDING)
	local fire = stove:GetPivot().Position
	local from = Vector3.new(fire.X, floor.Position.Y, fire.Z)
	local way = (floor.Position - from).Unit
	return CFrame.lookAt(from + way * FROM_STOVE + up, from + up)
end

local function getUp(humanoid: Humanoid)
	local seat = humanoid.SeatPart
	local weld = seat and seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
end

-- Gives the farm that a player wakes up on. There is one farm until two-farms,
-- and guests are at home there too.
local function homeOf(_player: Player): string?
	local farm = FarmServerService:GetFarms()[1]
	return if farm then farm.Id else nil
end

local function bring(player: Player, place: CFrame)
	-- The farm may be far away, and then it isn't on the player's device yet.
	pcall(function()
		player:RequestStreamAroundAsync(place.Position, PATIENCE)
	end)
	local character = player.Character
	if character and character.PrimaryPart then
		character:PivotTo(place)
		PartServerService:Drop(player)
	end
end

local function onFainted(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		getUp(humanoid)
	end
	task.wait(WHITE)
	local farmId = homeOf(player)
	local place = if farmId then wakingPlace(farmId) else nil
	if place then
		bring(player, place)
	end
	-- Without a farm they wake up where they are, half warm again.
	SurvivalServerService:WakeUp(player)
end

function Module:Init()
	SurvivalServerService.Fainted:Connect(function(player: Player)
		task.spawn(onFainted, player)
	end)
end

return Module
