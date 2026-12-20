--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const RateLimiter = require("@game/ServerScriptService/Modules/Utilities/RateLimiter")

const SprayNetwork = require("./SprayNetwork")
const SprayRules = require("./SprayRules")
const SpraySharedService = require("./SpraySharedService")
const SprayTypes = require("./SprayTypes")

-- Seconds between checks of who stands in a bay.
const PRESENCE_INTERVAL = 0.2
-- The most seconds of spray one tick credits, so a server hitch can't turn
-- into one huge clean.
const MAX_TICK = 0.25

type SprayHit = SprayTypes.SprayHit

type Sprayer = {
	Player: Player,
	Washer: Tool?,
	Nozzle: Attachment?,
	Zone: BasePart?,
	IsSpraying: boolean,
	Aim: Vector3?,
	LastAimTime: number,
	AimLimiter: RateLimiter.RateLimiter,
}

local Module = setmetatable({}, SpraySharedService)

local sprayers: { [Player]: Sprayer } = {}
local sprayedCallbacks: { (SprayHit, number) -> () } = {}
local presenceElapsed = 0
local sprayElapsed = 0

local function getSprayer(player: Player): Sprayer
	local sprayer: Sprayer? = sprayers[player]
	if sprayer then
		return sprayer
	end

	local settings = Module:GetSettings()
	local newSprayer = {
		Player = player,
		Washer = nil,
		Nozzle = nil,
		Zone = nil,
		IsSpraying = false,
		Aim = nil,
		LastAimTime = 0,
		AimLimiter = RateLimiter.new(settings.RateLimit.PerSecond, settings.RateLimit.Burst),
	}
	sprayers[player] = newSprayer
	return newSprayer
end

local function getLivingRoot(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not humanoid or humanoid.Health <= 0 then
		return nil, nil
	end
	return humanoid.RootPart, humanoid
end

local function findZone(position: Vector3): BasePart?
	for _, zone in CollectionService:GetTagged(Module:GetBayZoneTag()) do
		if zone:IsA("BasePart") and SprayRules.isInZone(position, zone.CFrame, zone.Size, 0) then
			return zone
		end
	end
	return nil
end

local function giveWasher(sprayer: Sprayer, humanoid: Humanoid, zone: BasePart)
	local washer = SprayTypes.PressureWasher:Clone()
	washer.Parent = sprayer.Player:FindFirstChildOfClass("Backpack")
	humanoid:EquipTool(washer)

	sprayer.Washer = washer
	sprayer.Nozzle = (washer:FindFirstChild("Handle") :: BasePart):FindFirstChild(
			"Nozzle"
		) :: Attachment
	sprayer.Zone = zone
end

local function takeWasher(sprayer: Sprayer)
	if sprayer.Washer then
		sprayer.Washer:Destroy()
	end
	sprayer.Washer = nil
	sprayer.Nozzle = nil
	sprayer.Zone = nil
	sprayer.IsSpraying = false
	sprayer.Aim = nil
end

local function getEquippedNozzle(sprayer: Sprayer): Attachment?
	local washer = sprayer.Washer
	local character = sprayer.Player.Character
	if not washer or not character or washer.Parent ~= character then
		return nil
	end
	return sprayer.Nozzle
end

--[[
	Hands the washer to players who walk into a bay and takes it from players
	who leave, die, or lose it with their character. A washer that ends up in
	the Backpack goes back in hand, since the hotbar is hidden in a bay.
]]
local function updatePresence()
	local settings = Module:GetSettings()
	for _, player in Players:GetPlayers() do
		local sprayer = getSprayer(player)
		local root, humanoid = getLivingRoot(player)
		local washer = sprayer.Washer
		local zone = sprayer.Zone

		if washer and zone then
			local isStillInBay = root ~= nil
				and washer.Parent ~= nil
				-- Leaving takes the slack too, so standing on the edge doesn't
				-- flicker the washer.
				and SprayRules.isInZone(root.Position, zone.CFrame, zone.Size, settings.ZoneSlack)
			if not isStillInBay then
				takeWasher(sprayer)
			elseif humanoid and washer.Parent ~= player.Character then
				humanoid:EquipTool(washer)
			end
		elseif root and humanoid then
			local newZone = findZone(root.Position)
			if newZone then
				giveWasher(sprayer, humanoid, newZone)
			end
		end
	end
end

local function getCharacters(): { Instance }
	local characters = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	return characters
end

local function spray(deltaTime: number)
	debug.profilebegin("SprayServerService:Spray")
	local settings = Module:GetSettings()
	local reach = settings.MaxRange + settings.RangeSlack
	local now = os.clock()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = getCharacters()

	local relay = {}
	for player, sprayer in sprayers do
		local aim = sprayer.Aim
		if not sprayer.IsSpraying or not aim then
			continue
		end
		if now - sprayer.LastAimTime > settings.AimTimeout then
			sprayer.Aim = nil
			continue
		end

		local nozzle = getEquippedNozzle(sprayer)
		if not nozzle then
			continue
		end

		local origin = nozzle.WorldPosition
		local offset = aim - origin
		if offset.Magnitude < 1e-3 then
			continue
		end
		local direction = offset.Unit

		local result = workspace:Raycast(origin, direction * reach, params)
		local target = if result
			then result.Position
			else origin + direction * math.min(offset.Magnitude, reach)
		table.insert(relay, { UserId = player.UserId, Target = target })

		local spot = if result then SprayRules.getSpot(result.Distance, settings) else nil
		if not result or not spot then
			continue
		end

		local hit = {
			Part = result.Instance :: BasePart,
			Origin = origin,
			Center = result.Position,
			Radius = spot.Radius,
			Strength = spot.Strength,
			EdgeStrength = spot.EdgeStrength,
		}
		for _, callback in sprayedCallbacks do
			callback(hit, deltaTime)
		end
	end

	if #relay > 0 then
		SprayNetwork.SprayRelay:FireAllClients(SprayNetwork.encodeRelay(relay))
	end
	debug.profileend()
end

local function onHeartbeat(deltaTime: number)
	presenceElapsed += deltaTime
	if presenceElapsed >= PRESENCE_INTERVAL then
		presenceElapsed = 0
		updatePresence()
	end

	sprayElapsed += deltaTime
	if sprayElapsed >= 1 / Module:GetSettings().AimsPerSecond then
		spray(math.min(sprayElapsed, MAX_TICK))
		sprayElapsed = 0
	end
end

local function onSetSpraying(player: Player, isSpraying: unknown)
	if typeof(isSpraying) ~= "boolean" then
		return
	end

	-- No rate limit: this only stores the latest flag, and dropping one would
	-- leave a held spray stuck off. What spraying costs is limited per aim.
	local sprayer: Sprayer? = sprayers[player]
	if not sprayer then
		return
	end

	sprayer.IsSpraying = isSpraying and getEquippedNozzle(sprayer) ~= nil
	if not sprayer.IsSpraying then
		sprayer.Aim = nil
	end
end

local function onSprayAim(player: Player, aim: unknown)
	local sprayer: Sprayer? = sprayers[player]
	local now = os.clock()
	if not sprayer or not sprayer.AimLimiter:TryConsume(now) or not sprayer.IsSpraying then
		return
	end

	local nozzle = getEquippedNozzle(sprayer)
	local root = getLivingRoot(player)
	local zone = sprayer.Zone
	if not nozzle or not root or not zone then
		return
	end

	local checkedAim = SprayRules.checkAim(aim, {
		Nozzle = nozzle.WorldPosition,
		RootPosition = root.Position,
		ZoneCFrame = zone.CFrame,
		ZoneSize = zone.Size,
	}, Module:GetSettings())
	if not checkedAim then
		return
	end

	sprayer.Aim = checkedAim
	sprayer.LastAimTime = now
end

local function onPlayerRemoving(player: Player)
	local sprayer: Sprayer? = sprayers[player]
	if sprayer then
		takeWasher(sprayer)
	end
	sprayers[player] = nil
end

--[[
	Calls callback for every spray tick that lands on something, with the hit
	and the seconds of spray it carries.
]]
function Module:OnSprayed(callback: (SprayHit, number) -> ())
	table.insert(sprayedCallbacks, callback)
end

function Module:Start()
	SprayNetwork.SetSpraying.OnServerEvent:Connect(onSetSpraying)
	SprayNetwork.SprayAim.OnServerEvent:Connect(onSprayAim)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return Module
