--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ProximityPromptService = game:GetService("ProximityPromptService")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const source = Vide.source

const ChassisRunner = require("./ChassisRunner")
const DriverInput = require("./ServerAuthority/DriverInput")
const DrivingAssists = require("./DrivingAssists")
const DrivingCamera = require("./DrivingCamera")
const DrivingControls = require("./DrivingControls")
const DrivingScreen = require("./DrivingScreen")
const GripCatalog = require("./GripCatalog")
const PredictedDriving = require("./ServerAuthority/PredictedDriving")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const ScreenFacts = require("./ScreenFacts")
const StopMeter = require("./StopMeter")
const TowRope = require("./TowRope")
const Units = require("./Units")
const Upright = require("./Upright")
const VehicleSharedService = require("./VehicleSharedService")
const VehicleTypes = require("./VehicleTypes")
const WheelRig = require("./WheelRig")
const standBeside = require("./standBeside")
const watchSeat = require("./watchSeat")

const TOUCH_SETTINGS: DrivingAssists.Settings = {
	Steering = "Strong",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}
-- A key is full throttle or none. Without the grip helper that spins the car
-- round in every bend on snow.
const KEY_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = true,
	HasBrakeHelper = false,
}
const NO_READINGS: VehicleTypes.Readings = {
	Speed = 0,
	Revs = 0,
	Gear = 0,
	HasHigherGear = false,
	IsBraking = false,
	Wheels = {},
}

const SCREEN_HZ = 15
const KMH_PER_STUD = Units.MetresPerStud * 3.6
-- The server needs a moment to take the car over from its driver.
const HAND_OVER_SECONDS = 1

type TowedCar = {
	Model: Model,
	Runner: ChassisRunner.ChassisRunner,
}

type Drive = {
	Model: Model,
	Block: BasePart,
	Humanoid: Humanoid,
	Runner: ChassisRunner.ChassisRunner,
	-- The car on this one's rope
	Towed: TowedCar?,
	Rig: WheelRig.WheelRig,
	StopMeter: StopMeter.State,
	UprightAt: number,
	HadChat: boolean,
}

type Sitting = {
	Humanoid: Humanoid,
	Seat: BasePart,
	Camera: DrivingCamera.DrivingCamera,
}

--[[
	Drives the car whose driver's seat this player sits in. The driver's device
	owns the car's physics, so it runs the whole chassis itself. In a place with
	Server Authority it only says what the driver does.
]]
local Module = setmetatable({}, VehicleSharedService)

local controls: DrivingControls.DrivingControls
local drive: Drive? = nil
-- With Server Authority only
local driverInput: DriverInput.DriverInput? = nil
-- The seat this player sits in, in any car.
local sitting: Sitting? = nil
-- The car this player just stopped driving, until the server holds it up.
local leftCar: { Drive: Drive, SecondsLeft: number }? = nil

const isDriving = source(false)
-- Whether this player sits in a car, but not at its wheel
const isRiding = source(false)
const readings = source(NO_READINGS)
-- Metres that the last stop from 50 km/h took
const lastStop = source(nil :: number?)
const tyre = source("Winter" :: GripCatalog.Tyre)
-- What the player picked, or nil for what suits their controls.
const pickedSettings = source(nil :: DrivingAssists.Settings?)

local function getSettings(): DrivingAssists.Settings
	local picked = pickedSettings()
	if picked then
		return picked
	elseif ScreenFacts.isTouch() then
		return TOUCH_SETTINGS
	end
	return if ScreenFacts.isGamepad() then DrivingAssists.AllOff else KEY_SETTINGS
end

-- What the wheels of the car this player drives do, or nil while they drive none.
function Module:GetReadings(): VehicleTypes.Readings?
	return if drive then drive.Runner:GetReadings() else nil
end

-- The chat window lies over the driving screen and takes its clicks. Answers
-- whether it was open. Both calls fail in a game without Roblox's chat.
local function closeChat(): boolean
	local isAnswered, wasOpen = pcall(function(): boolean
		local isOpen = StarterGui:GetCore("ChatActive")
		StarterGui:SetCore("ChatActive", false)
		return isOpen
	end)
	return isAnswered and wasOpen
end

local function stopDriving()
	local ended = drive
	if not ended then
		return
	end
	drive = nil
	isDriving(false)
	controls:SetDriving(false)
	if not Module.HasServerAuthority then
		leftCar = { Drive = ended, SecondsLeft = HAND_OVER_SECONDS }
	end
	ended.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	-- Also when another system had them off as the driver sat down, because a
	-- player on a phone can't walk without them.
	GuiService.TouchControlsEnabled = true
	if ended.HadChat then
		StarterGui:SetCore("ChatActive", true)
	end
end

local function startDriving(model: Model, vehicle: VehicleTypes.Vehicle, humanoid: Humanoid)
	local block = model.PrimaryPart
	assert(block, "A car needs its MassBlock as PrimaryPart")
	leftCar = nil
	local runner: ChassisRunner.ChassisRunner = PredictedDriving:GetRunner(model)
		or ChassisRunner.new(model, vehicle)
	if not Module.HasServerAuthority then
		runner:Reset()
	end
	drive = {
		Model = model,
		Block = block,
		Humanoid = humanoid,
		Runner = runner,
		Towed = nil,
		Rig = WheelRig.new(model),
		StopMeter = StopMeter.newState(),
		UprightAt = 0,
		HadChat = closeChat(),
	}
	-- A jump throws a seated player out of the seat.
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	GuiService.TouchControlsEnabled = false
	controls:SetDriving(true)
	isDriving(true)
end

local function leaveCar()
	stopDriving()
	if not sitting then
		return
	end
	sitting.Camera:Destroy()
	sitting = nil
	isRiding(false)
	controls:SetSeated(false)
	ProximityPromptService.Enabled = true
end

local function onSeatChanged(humanoid: Humanoid, seat: BasePart?)
	local left = sitting
	leaveCar()
	if left and not seat and not Module.HasServerAuthority then
		standBeside(humanoid, left.Seat)
	end
	local model = if seat then seat:FindFirstAncestorOfClass("Model") else nil
	local vehicle = if model then Module:GetVehicle(model) else nil
	if not (seat and model and vehicle) then
		return
	end

	sitting = {
		Humanoid = humanoid,
		Seat = seat,
		Camera = DrivingCamera.new(model, seat, vehicle),
	}
	controls:SetSeated(true)
	-- The prompts of the car's other seats would cover the road, and they
	-- take the key that shifts up.
	ProximityPromptService.Enabled = false
	if seat.Name == VehicleSharedService.DriverSeat then
		startDriving(model, vehicle, humanoid)
	else
		isRiding(true)
	end
end

local function watchCharacterAsync(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 30)
	if humanoid and humanoid:IsA("Humanoid") then
		watchSeat(humanoid, function(seat: BasePart?)
			onSeatChanged(humanoid, seat)
		end)
		humanoid.Died:Connect(leaveCar)
	end
end

-- While the server holds a car, the speed on this device is its own. The car
-- would drive off with it once it is let go.
local function stopWhileHeld(block: BasePart)
	if block.Anchored then
		block.AssemblyLinearVelocity = Vector3.zero
		block.AssemblyAngularVelocity = Vector3.zero
	end
end

-- The car on this one's rope belongs to this device too.
local function holdTowedCar(current: Drive, dt: number)
	local model = TowRope.getTowed(current.Model)
	local vehicle = if model then Module:GetVehicle(model) else nil
	if not (model and vehicle) then
		return
	end
	local before = current.Towed
	local towed: TowedCar = if before and before.Model == model
		then before
		else { Model = model, Runner = ChassisRunner.new(model, vehicle) }
	current.Towed = towed
	if model.PrimaryPart then
		stopWhileHeld(model.PrimaryPart)
	end
	towed.Runner:Hold(dt)
end

local function step(dt: number)
	if leftCar then
		leftCar.Drive.Runner:Hold(dt)
		holdTowedCar(leftCar.Drive, dt)
		leftCar.SecondsLeft -= dt
		if leftCar.SecondsLeft <= 0 then
			leftCar = nil
		end
	end
	local current = drive
	if not current then
		return
	end
	debug.profilebegin("VehicleDriver")
	stopWhileHeld(current.Block)
	local runner = current.Runner
	local pressed = controls:Read()
	if driverInput then
		driverInput:Send(pressed, getSettings(), tyre())
	else
		runner:Step({
			Controls = pressed,
			Settings = getSettings(),
			Road = Module:FindRoad(current.Block.Position),
		}, tyre(), dt)
		holdTowedCar(current, dt)
	end
	current.Rig:Update(runner.Contacts, runner.State, dt)
	local speed = current.Block.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD
	current.StopMeter = StopMeter.step(current.StopMeter, speed, pressed.Brake > 0, dt)
	debug.profileend()
end

local function onPutUpright()
	local current = drive
	if not current or os.clock() - current.UprightAt < Upright.PauseSeconds then
		return
	end
	if driverInput then
		driverInput:PutUpright()
	elseif not Upright.help(current.Model) then
		return
	end
	current.UprightAt = os.clock()
	-- This is no stop to measure, so the brake counts as let go.
	current.StopMeter = StopMeter.step(current.StopMeter, 0, false, 0)
end

local function switchView()
	if sitting then
		sitting.Camera:SwitchView()
	end
end

local function leave()
	if driverInput then
		driverInput:Leave()
	elseif sitting then
		sitting.Humanoid.Sit = false
	end
end

function Module:Start()
	controls = DrivingControls.new()
	controls:OnPressed("SwitchView", switchView)
	controls:OnPressed("PutUpright", onPutUpright)
	controls:OnPressed("Leave", leave)

	local player = Players.LocalPlayer
	if Module.HasServerAuthority then
		task.spawn(function()
			driverInput = DriverInput.newAsync(player)
		end)
	end
	player.CharacterAdded:Connect(watchCharacterAsync)
	player.CharacterRemoving:Connect(leaveCar)
	if player.Character then
		task.spawn(watchCharacterAsync, player.Character)
	end

	task.spawn(DrivingScreen.mountAsync, {
		IsDriving = isDriving,
		IsRiding = isRiding,
		Controls = controls,
		Readings = readings,
		LastStop = lastStop,
		Tyre = tyre,
		Settings = getSettings,
		OnPickTyre = function(picked: GripCatalog.Tyre)
			tyre(picked)
		end,
		OnPickSettings = function(picked: DrivingAssists.Settings)
			pickedSettings(picked)
		end,
	})

	RunService.PreSimulation:Connect(step)
	SchedulerSharedService:Every("VehicleScreen", SCREEN_HZ, function()
		if drive then
			-- A system that took them away before the drive may give them back
			-- now, right over the steering buttons.
			GuiService.TouchControlsEnabled = false
			readings(drive.Runner:GetReadings())
			lastStop(drive.StopMeter.LastStop)
		end
	end)
end

return Module
