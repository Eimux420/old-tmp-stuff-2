--!strict

const Players = game:GetService("Players")

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)
const VanRules = require("../SystemPackage/VanRules")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const WakeLook = require("./WakeLook")
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)

--[[
	Whoever faints wakes up at home beside the stove. What they held lies beside
	them, and nobody sends a bill. The van stands at the gate again, unless a
	friend is still out there with it.
]]
local Module = {}

-- Seconds until the player's screen is white, so that nobody sees the jump
const WHITE = 2.5
-- Studs from the stove's middle, towards the middle of the room
const FROM_STOVE = 6
const STANDING = 3
-- From the middle of a standing body up to its eyes, and from the floor to the
-- fire in the stove
const EYES = 1.5
const FIRE = 2.5

-- Beside the stove, and the way to look at its fire from there
local function wakingPlace(farmId: string): (CFrame?, Vector3?)
	local house = FarmServerService:Find(farmId, "House")
	local stove = FarmServerService:Find(farmId, "Stove")
	local floor = if house then house.PrimaryPart else nil
	if stove == nil or floor == nil then
		return nil, nil
	end
	local up = Vector3.yAxis * (floor.Size.Y / 2 + STANDING)
	local fire = stove:GetPivot().Position
	local from = Vector3.new(fire.X, floor.Position.Y, fire.Z)
	local way = (floor.Position - from).Unit
	local place = CFrame.lookAt(from + way * FROM_STOVE + up, from + up)
	local eyes = place.Position + Vector3.yAxis * EYES
	local flames = from + Vector3.yAxis * (floor.Size.Y / 2 + FIRE)
	return place, (flames - eyes).Unit
end

-- Gives the farm that a player wakes up on. There is one farm until two-farms,
-- and visitors are at home there too.
local function homeOf(_player: Player): string?
	local farm = FarmServerService:GetFarms()[1]
	return if farm then farm.Id else nil
end

local function isVanNeeded(farmId: string, fainted: Player): boolean
	local farm = FarmServerService:GetFarm(farmId)
	local van = if farm then VehicleServerService:Find(farm.VanId) else nil
	if farm == nil or van == nil then
		return false
	end
	local others: { Vector3 } = {}
	for _, player in Players:GetPlayers() do
		local body = player.Character
		if player ~= fainted and body and homeOf(player) == farmId then
			table.insert(others, body:GetPivot().Position)
		end
	end
	return VanRules.isNeeded(van:GetPivot().Position, farm.Frame.Position, others)
end

local function onFainted(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
	task.wait(WHITE)
	if player.Character ~= character then
		-- The farm went away meanwhile, or they fell out of the world. The new body is
		-- where it belongs, perhaps in the van.
		SurvivalServerService:WakeUp(player)
		return
	end
	local farmId = homeOf(player)
	local place: CFrame?, look: Vector3? = nil, nil
	if farmId then
		place, look = wakingPlace(farmId)
	end
	if place then
		-- It fails for a player who leaves meanwhile. It also gets them out of a
		-- seat, because they could have sat down again before all was white.
		local isDone, isHome = pcall(bringPlayerAsync, player, place)
		if isDone and isHome then
			PartServerService:Drop(player)
			player:SetAttribute(WakeLook.Attribute, look)
		end
	end
	-- Without a farm they wake up where they are, half warm again.
	SurvivalServerService:WakeUp(player)
	if farmId and FarmServerService:GetFarm(farmId) and not isVanNeeded(farmId, player) then
		-- It stays where it is while somebody else sits in it.
		FarmServerService:BringVanHome(farmId)
	end
end

function Module:Init()
	SurvivalServerService.Fainted:Connect(function(player: Player)
		task.spawn(onFainted, player)
	end)
end

return Module
