--!strict

const ContentProvider = game:GetService("ContentProvider")
const ContextActionService = game:GetService("ContextActionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")
const UserInputService = game:GetService("UserInputService")

const SprayNetwork = require("./SprayNetwork")
const SpraySharedService = require("./SpraySharedService")
const SprayTypes = require("./SprayTypes")

const SPRAY_ACTION = "PressureWasherSpray"
-- Studs a camera ray looks ahead for something to aim at.
const AIM_DISTANCE = 300
-- Seconds without a relay entry before another player's stream stops.
const RELAY_TIMEOUT = 0.3
-- How quickly another player's stream catches up with its latest relayed
-- end, per second.
const RELAY_SMOOTHING = 15

-- After these inputs the spray follows the mouse. After touch or a gamepad it
-- goes through the middle of the screen.
const POINTER_INPUTS: { [Enum.UserInputType]: boolean } = {
	[Enum.UserInputType.Keyboard] = true,
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.MouseButton2] = true,
	[Enum.UserInputType.MouseButton3] = true,
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.MouseWheel] = true,
}

--[[
	The visible spray of one washer: its stream, mist, and sound, and a
	client-only impact part where the stream lands.
]]
type Effect = {
	Washer: Tool,
	Nozzle: Attachment,
	Stream: Beam,
	Mist: ParticleEmitter,
	Sound: Sound,
	Impact: Part,
	Splash: ParticleEmitter,
	Target: Vector3,
	ShownTarget: Vector3,
	LastSeen: number,
}

local Module = setmetatable({}, SpraySharedService)

local localPlayer = Players.LocalPlayer
local equippedWasher: Tool? = nil
local isSpraying = false
local aimElapsed = 0
local localEffect: Effect? = nil
local remoteEffects: { [Player]: Effect } = {}
local characterConnections: { RBXScriptConnection } = {}

local function getCharacters(): { Instance }
	local characters = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end
	return characters
end

local function createEffect(washer: Tool, target: Vector3): Effect?
	local handle = washer:FindFirstChild("Handle")
	if not handle then
		return nil
	end

	local nozzle = handle:FindFirstChild("Nozzle") :: Attachment
	local stream = handle:FindFirstChild("Stream") :: Beam
	local sound = handle:FindFirstChild("SpraySound") :: Sound
	local mist = nozzle:FindFirstChild("Mist") :: ParticleEmitter

	local impact = SprayTypes.SprayImpact:Clone()
	local impactTarget = impact:FindFirstChild("Target") :: Attachment
	impact.Parent = workspace

	stream.Attachment0 = nozzle
	stream.Attachment1 = impactTarget
	stream.Enabled = true
	mist.Enabled = true
	sound:Play()

	return {
		Washer = washer,
		Nozzle = nozzle,
		Stream = stream,
		Mist = mist,
		Sound = sound,
		Impact = impact,
		Splash = impactTarget:FindFirstChild("Splash") :: ParticleEmitter,
		Target = target,
		ShownTarget = target,
		LastSeen = os.clock(),
	}
end

local function destroyEffect(effect: Effect)
	effect.Stream.Enabled = false
	effect.Stream.Attachment1 = nil
	effect.Mist.Enabled = false
	effect.Sound:Stop()
	effect.Impact:Destroy()
end

--[[
	Points a washer's stream at target. Like the server, the stream stops at
	the first thing in its way, and at the edge of the washer's reach.
]]
local function updateEffect(effect: Effect, target: Vector3, params: RaycastParams)
	local settings = Module:GetSettings()
	local origin = effect.Nozzle.WorldPosition
	local offset = target - origin
	if offset.Magnitude < 1e-3 then
		return
	end

	local direction = offset.Unit
	local reach = settings.MaxRange + settings.RangeSlack
	local result = workspace:Raycast(origin, direction * reach, params)
	local endPosition = if result
		then result.Position
		else origin + direction * math.min(offset.Magnitude, reach)
	local normal = if result then result.Normal else -direction
	local reference = if math.abs(normal.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis

	effect.Impact.CFrame = CFrame.fromMatrix(endPosition, normal:Cross(reference).Unit, normal)
	effect.Splash.Enabled = result ~= nil
end

local function getAimPoint(params: RaycastParams): Vector3
	local camera = workspace.CurrentCamera
	local screenPoint = if POINTER_INPUTS[UserInputService:GetLastInputType()]
		then UserInputService:GetMouseLocation()
		else camera.ViewportSize / 2
	local ray = camera:ViewportPointToRay(screenPoint.X, screenPoint.Y)
	local result = workspace:Raycast(ray.Origin, ray.Direction * AIM_DISTANCE, params)
	return if result then result.Position else ray.Origin + ray.Direction * AIM_DISTANCE
end

local function startSpraying()
	local washer = equippedWasher
	if not washer or isSpraying then
		return
	end

	isSpraying = true
	aimElapsed = math.huge
	SprayNetwork.SetSpraying:FireServer(true)
	localEffect = createEffect(washer, washer:GetPivot().Position)
end

local function stopSpraying()
	if not isSpraying then
		return
	end

	isSpraying = false
	SprayNetwork.SetSpraying:FireServer(false)
	if localEffect then
		destroyEffect(localEffect)
		localEffect = nil
	end
end

local function onSprayAction(
	_actionName: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		startSpraying()
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		stopSpraying()
	end
	return Enum.ContextActionResult.Sink
end

local function onWasherEquipped(washer: Tool)
	if equippedWasher == washer then
		return
	end

	equippedWasher = washer
	-- The washer is the only tool, and it comes and goes with the bay.
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	ContextActionService:BindAction(
		SPRAY_ACTION,
		onSprayAction,
		true,
		Enum.UserInputType.MouseButton1,
		Enum.KeyCode.ButtonR2
	)
	ContextActionService:SetTitle(SPRAY_ACTION, "Spray")
end

local function onWasherUnequipped()
	stopSpraying()
	equippedWasher = nil
	ContextActionService:UnbindAction(SPRAY_ACTION)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
end

local function isWasher(instance: Instance): boolean
	return instance:IsA("Tool") and instance.Name == SprayTypes.PressureWasher.Name
end

local function onCharacterAdded(character: Model)
	table.insert(
		characterConnections,
		character.ChildAdded:Connect(function(child)
			if isWasher(child) then
				onWasherEquipped(child :: Tool)
			end
		end)
	)
	table.insert(
		characterConnections,
		character.ChildRemoved:Connect(function(child)
			if child == equippedWasher then
				onWasherUnequipped()
			end
		end)
	)

	for _, child in character:GetChildren() do
		if isWasher(child) then
			onWasherEquipped(child :: Tool)
		end
	end
end

local function onCharacterRemoving()
	-- An old character may only be parented to nil, not destroyed, and these
	-- connections would keep it alive.
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)

	if equippedWasher then
		onWasherUnequipped()
	end
end

local function onRelay(data: buffer)
	local now = os.clock()
	for _, entry in SprayNetwork.decodeRelay(data) do
		local player = Players:GetPlayerByUserId(entry.UserId)
		if not player or player == localPlayer or not player.Character then
			continue
		end

		local washer = player.Character:FindFirstChild(SprayTypes.PressureWasher.Name)
		if not washer or not washer:IsA("Tool") then
			continue
		end

		local effect: Effect? = remoteEffects[player]
		if effect and effect.Washer ~= washer then
			destroyEffect(effect)
			effect = nil
		end
		if not effect then
			effect = createEffect(washer, entry.Target)
			remoteEffects[player] = effect
		end

		if effect then
			effect.Target = entry.Target
			effect.LastSeen = now
		end
	end
end

local function onPreRender(deltaTime: number)
	debug.profilebegin("SprayClientService:Update")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = getCharacters()

	if isSpraying then
		local aim = getAimPoint(params)
		if localEffect then
			updateEffect(localEffect, aim, params)
		end

		aimElapsed += deltaTime
		if aimElapsed >= 1 / Module:GetSettings().AimsPerSecond then
			aimElapsed = 0
			SprayNetwork.SprayAim:FireServer(aim)
		end
	end

	local now = os.clock()
	local blend = 1 - math.exp(-RELAY_SMOOTHING * deltaTime)
	for player, effect in remoteEffects do
		if now - effect.LastSeen > RELAY_TIMEOUT or effect.Washer.Parent ~= player.Character then
			destroyEffect(effect)
			remoteEffects[player] = nil
			continue
		end

		effect.ShownTarget = effect.ShownTarget:Lerp(effect.Target, blend)
		updateEffect(effect, effect.ShownTarget, params)
	end
	debug.profileend()
end

function Module:Start()
	localPlayer.CharacterAdded:Connect(onCharacterAdded)
	localPlayer.CharacterRemoving:Connect(onCharacterRemoving)
	if localPlayer.Character then
		onCharacterAdded(localPlayer.Character)
	end

	SprayNetwork.SprayRelay.OnClientEvent:Connect(onRelay)
	RunService.PreRender:Connect(onPreRender)

	task.spawn(function()
		-- Loads the spray sound before the first spray, so it starts on time.
		ContentProvider:PreloadAsync({ SprayTypes.PressureWasher })
	end)
end

return Module
