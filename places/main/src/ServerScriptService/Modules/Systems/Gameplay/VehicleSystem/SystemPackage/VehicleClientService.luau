--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ProximityPromptService = game:GetService("ProximityPromptService")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const source = Vide.source

const ChassisRunner = require("./ChassisRunner")
const DrivingAssists = require("./DrivingAssists")
const DrivingCamera = require("./DrivingCamera")
const DrivingControls = require("./DrivingControls")
const DrivingScreen = require("./DrivingScreen")
const GripCatalog = require("./GripCatalog")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const ScreenFacts = require("./ScreenFacts")
const StopMeter = require("./StopMeter")
const Units = require("./Units")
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
-- Studs the car is lifted when it is put back on its wheels
const UPRIGHT_LIFT = 3
-- That works for a car that leans over, or that is about to be stuck: one with
-- a lower up direction than this, or slower than this many studs per second.
const LEANING_UP = 0.7
const STUCK_SPEED = 5
const UPRIGHT_PAUSE = 2
-- The server needs a moment to take the car over from its driver.
const HAND_OVER_SECONDS = 1

type Drive = {
	Model: Model,
	Block: BasePart,
	Humanoid: Humanoid,
	Runner: ChassisRunner.ChassisRunner,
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
	owns the car's physics, so it runs the whole chassis itself.
]]
local Module = setmetatable({}, VehicleSharedService)

local controls: DrivingControls.DrivingControls
local drive: Drive? = nil
local findRoad: ((position: Vector3) -> Vector3?)? = nil
-- The seat this player sits in, in any car.
local sitting: Sitting? = nil
-- The car this player just stopped driving, until the server holds it up.
local leftCar: { Runner: ChassisRunner.ChassisRunner, SecondsLeft: number }? = nil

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

--[[
	Tells the strong steering assist which way the road goes at a place, or nil
	where there is none.
]]
function Module:SetRoadFinder(finder: (position: Vector3) -> Vector3?)
	findRoad = finder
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
	leftCar = { Runner = ended.Runner, SecondsLeft = HAND_OVER_SECONDS }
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
	drive = {
		Model = model,
		Block = block,
		Humanoid = humanoid,
		Runner = ChassisRunner.new(model, vehicle),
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
	if left and not seat then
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

local function step(dt: number)
	if leftCar then
		leftCar.Runner:Hold(dt)
		leftCar.SecondsLeft -= dt
		if leftCar.SecondsLeft <= 0 then
			leftCar = nil
		end
	end
	local current = drive
	if not current then
		return
	end
	debug.profilebegin("VehicleChassis")
	if current.Block.Anchored then
		-- The server holds the car, but the speed on this device is its own.
		-- The car would drive off with it.
		current.Block.AssemblyLinearVelocity = Vector3.zero
		current.Block.AssemblyAngularVelocity = Vector3.zero
	end
	local runner = current.Runner
	local pressed = controls:Read()
	runner:Step({
		Controls = pressed,
		Settings = getSettings(),
		Road = if findRoad then findRoad(current.Block.Position) else nil,
	}, tyre(), dt)
	current.Rig:Update(runner.Contacts, runner.State, dt)
	local speed = current.Block.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD
	current.StopMeter = StopMeter.step(current.StopMeter, speed, pressed.Brake > 0, dt)
	debug.profileend()
end

-- Puts a car that lies on its side or its roof back on its wheels, and frees
-- one that is stuck.
local function putUpright()
	local current = drive
	if not current or os.clock() - current.UprightAt < UPRIGHT_PAUSE then
		return
	end
	local pivot = current.Model:GetPivot()
	local speed = current.Block.AssemblyLinearVelocity.Magnitude
	if pivot.UpVector.Y > LEANING_UP and speed > STUCK_SPEED then
		return
	end
	current.UprightAt = os.clock()
	-- This is no stop to measure, so the brake counts as let go.
	current.StopMeter = StopMeter.step(current.StopMeter, 0, false, 0)
	local ahead = pivot.LookVector * Vector3.new(1, 0, 1)
	local level = if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zAxis
	current.Model:PivotTo(CFrame.lookAlong(pivot.Position + Vector3.new(0, UPRIGHT_LIFT, 0), level))
	current.Block.AssemblyLinearVelocity = Vector3.zero
	current.Block.AssemblyAngularVelocity = Vector3.zero
end

local function switchView()
	if sitting then
		sitting.Camera:SwitchView()
	end
end

local function leave()
	if sitting then
		sitting.Humanoid.Sit = false
	end
end

function Module:Start()
	controls = DrivingControls.new()
	controls:OnPressed("SwitchView", switchView)
	controls:OnPressed("PutUpright", putUpright)
	controls:OnPressed("Leave", leave)

	local player = Players.LocalPlayer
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
