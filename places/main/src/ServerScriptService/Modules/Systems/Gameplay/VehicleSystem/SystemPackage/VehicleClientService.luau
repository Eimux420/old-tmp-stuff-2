--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const source = Vide.source

const ChassisRunner = require("./ChassisRunner")
const DrivenTime = require("./DrivenTime")
const DrivingAssists = require("./DrivingAssists")
const DrivingCamera = require("./DrivingCamera")
const DrivingControls = require("./DrivingControls")
const DrivingScreen = require("./DrivingScreen")
const FriendBodies = require("./FriendBodies")
const FriendCars = require("./FriendCars")
const GripCatalog = require("./GripCatalog")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const PlayerControls = require("@game/ServerScriptService/Modules/Utilities/PlayerControls")
const RowPlace = require("./DrivingScreen/RowPlace")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenFacts = require("./ScreenFacts")
const SteeringHands = require("./SteeringHands")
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
-- The gears change by themselves for everybody. A key is full throttle or none.
-- Without the grip helper that spins the car round in every bend on snow.
const KEY_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = false,
}
const PAD_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = true,
	HasGripHelper = false,
	HasBrakeHelper = false,
}
-- The names under which this borrows from PlayerControls
const IN_SEAT = "VehicleSeat"
const AT_WHEEL = "VehicleWheel"
const NO_READINGS: VehicleTypes.Readings = {
	Speed = 0,
	Revs = 0,
	Gear = 0,
	HasHigherGear = false,
	IsEngineRunning = false,
	IsBraking = false,
	Wheels = {},
}

const SCREEN_HZ = 15
-- Seconds between two messages Unstuck, as in Shared/Remotes, and a bit more
const ASK_PAUSE = 60.5
const KMH_PER_STUD = Units.MetresPerStud * 3.6
-- The server needs a moment to take the car over from its driver.
const HAND_OVER_SECONDS = 1
-- The SurvivalSystem writes it on each player: whether they are new to the game
const ROOKIE_ATTRIBUTE = "IsRookie"
-- Seconds of driving after which a new driver knows the keys, each time they sit
-- down
const LEARNING_SECONDS = 30

type TowedCar = {
	Model: Model,
	Runner: ChassisRunner.ChassisRunner,
}

type Drive = {
	Model: Model,
	Block: BasePart,
	Runner: ChassisRunner.ChassisRunner,
	-- The car on this one's rope
	Towed: TowedCar?,
	Rig: WheelRig.WheelRig,
	Friends: FriendBodies.FriendBodies,
	StopMeter: StopMeter.State,
	UprightAt: number,
	-- How far the driver has the gas pedal down
	Throttle: number,
	-- Seconds that the car has moved since this player sat down
	DrivenFor: number,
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

export type Starter = DrivingScreen.Starter
export type StarterButton = DrivingScreen.StarterButton
export type Gas = DrivingScreen.Gas
export type Thing = SteeringHands.Thing

local controls: DrivingControls.DrivingControls
local drive: Drive? = nil
-- The seat this player sits in, in any car.
local sitting: Sitting? = nil
-- The car this player just stopped driving, until the server holds it up.
local leftCar: { Drive: Drive, SecondsLeft: number }? = nil

const isDriving = source(false)
-- Whether this player sits in a car, but not at its wheel
const isRiding = source(false)
-- Whether this player looks out of their seat, and not at the car from behind
const isInSeatView = source(true)
const readings = source(NO_READINGS)
const isLearning = source(false)
const isTipped = source(false)
const hasTestTools = source(false)
-- How large the row of buttons on the screen of this player's seat is, in units
const rowSize = source(Vector2.zero)
local askedAt = -math.huge
const help = source({ Text = "Unstuck", IsReady = false, IsWaiting = false } :: DrivingScreen.Help)
-- Metres that the last stop from 50 km/h took
const lastStop = source(nil :: number?)
const tyre = source("Winter" :: GripCatalog.Tyre)
local starter: DrivingScreen.Starter? = nil
-- What the player picked, or nil for what suits their controls.
const pickedSettings = source(nil :: DrivingAssists.Settings?)

local function getSettings(): DrivingAssists.Settings
	local picked = pickedSettings()
	if picked then
		return picked
	elseif ScreenFacts.isTouch() then
		return TOUCH_SETTINGS
	end
	return if ScreenFacts.isGamepad() then PAD_SETTINGS else KEY_SETTINGS
end

-- What the wheels of the car this player drives do, or nil while they drive none.
function Module:GetReadings(): VehicleTypes.Readings?
	return if drive then drive.Runner:GetReadings() else nil
end

--[[
	Adds what starts an engine to the driving screen. Say it in an Init, before the
	screen is made.
]]
function Module:SetStarter(new: DrivingScreen.Starter)
	starter = new
end

--[[
	Where a button of another system has room on the screen of this player's seat: how
	many units its top right corner is from the right edge and from the top. It is nil
	while they sit in no car. What reads it follows it, as it reads Vide sources.
]]
function Module:GetFreePlace(): Vector2?
	if not (isDriving() or isRiding()) then
		return nil
	end
	local isStarting = isDriving() and starter ~= nil and starter.IsStarting()
	return RowPlace.nextTo(rowSize(), Screen.isPhone(), isStarting)
end

-- Shows the grips, the setup and the last stop on the driving screen, or hides them.
function Module:SwitchTestTools()
	hasTestTools(not hasTestTools())
end

-- How far down the gas is in the car this player drives, from 0 to 1. Backing up
-- by itself, the brake pedal is the gas.
function Module:GetThrottle(): number
	local current = drive
	if not current then
		return 0
	elseif Module:IsEngineRunning(current.Model) then
		return current.Runner.State.Assists.Throttle
	end
	return current.Throttle
end

-- How far the front wheels of the car this player drives are turned, from -1 (left)
-- to 1 (right).
function Module:GetSteer(): number
	return if drive then drive.Runner.State.Assists.Steer else 0
end

-- How far down the brake is in the car this player drives, from 0 to 1. A car that
-- stands holds it by itself.
function Module:GetBrake(): number
	return if drive then drive.Runner.State.Assists.Brake else 0
end

-- The gear of the car this player drives, which is below 0 in reverse.
function Module:GetGear(): number
	return if drive then drive.Runner.State.Engine.Gear else 0
end

-- Presses the gas for a thumb that came down on another button.
function Module:PressGas(throttle: number)
	controls:PressPedals(throttle, 0)
end

-- In the car this player drives the engine is worked out, and in every other one
-- it is a good guess.
function Module:GetEngineRpm(model: Model, throttle: number): number?
	local current = drive
	if current and current.Model == model and Module:IsEngineRunning(model) then
		return current.Runner.State.Engine.Rpm
	end
	return VehicleSharedService:GetEngineRpm(model, throttle)
end

-- Tilts the view of a player who sits in this car, in radians.
function Module:ShakeView(model: Model, tilt: number)
	if sitting and sitting.Seat:IsDescendantOf(model) then
		sitting.Camera:Shake(tilt)
	end
end

-- Takes the right hand of a player who drives this car to something beside the steering
-- wheel, or back to the wheel with nil. Only they see it.
function Module:Reach(model: Model, thing: Thing?)
	if sitting and sitting.Seat:IsDescendantOf(model) then
		sitting.Camera:Reach(thing)
	end
end

local function stopDriving()
	local ended = drive
	if not ended then
		return
	end
	drive = nil
	ended.Friends:Destroy()
	isDriving(false)
	controls:SetDriving(false)
	leftCar = { Drive = ended, SecondsLeft = HAND_OVER_SECONDS }
	PlayerControls:GiveBack(AT_WHEEL)
end

local function startDriving(model: Model, vehicle: VehicleTypes.Vehicle)
	local block = model.PrimaryPart
	assert(block, "A car needs its MassBlock as PrimaryPart")
	leftCar = nil
	drive = {
		Model = model,
		Block = block,
		Runner = ChassisRunner.new(model, vehicle),
		Towed = nil,
		Rig = WheelRig.new(model),
		Friends = FriendBodies.new(model),
		StopMeter = StopMeter.newState(),
		-- The X of a gamepad sits a player down, and a second one right after it
		-- must not lift the car.
		UprightAt = os.clock(),
		Throttle = 0,
		DrivenFor = 0,
	}
	-- A jump throws a seated player out of the seat, and the open chat lies over
	-- the driving screen and takes its clicks.
	PlayerControls:Borrow(AT_WHEEL, { "Thumbstick", "Chat", "Jump" })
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
	PlayerControls:GiveBack(IN_SEAT)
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

	local camera = DrivingCamera.new(model, seat, vehicle)
	sitting = { Humanoid = humanoid, Seat = seat, Camera = camera }
	isInSeatView(camera:GetView() == "Seat")
	controls:SetSeated(true)
	-- The prompts of the car's other seats would cover the road, and they
	-- take the key that shifts up.
	PlayerControls:Borrow(IN_SEAT, { "Camera", "SeatButtons" })
	if seat.Name == VehicleSharedService.DriverSeat then
		startDriving(model, vehicle)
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
	local camera = workspace.CurrentCamera
	if camera then
		FriendCars.step(camera.CFrame.Position, if drive then drive.Model else nil, dt)
	end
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
	current.Throttle = pressed.Throttle
	local isRunning = Module:IsEngineRunning(current.Model)
	if starter and starter.IsStarting() then
		-- A driver who starts the engine has no brake on a phone.
		if not isRunning then
			pressed.Brake = 1
		elseif pressed.Throttle == 0 then
			-- With the engine running the brake pedal would back up.
			pressed.IsHandbrakeOn = true
		end
	end
	runner:Step({
		Controls = pressed,
		Settings = getSettings(),
		Road = Module:FindRoad(current.Block.Position),
		IsEngineRunning = isRunning,
	}, tyre(), dt)
	holdTowedCar(current, dt)
	current.Rig:Update(runner.Contacts, runner.State, dt)
	local speed = current.Block.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD
	current.StopMeter = StopMeter.step(current.StopMeter, speed, pressed.Brake > 0, dt)
	current.DrivenFor = DrivenTime.step(current.DrivenFor, speed, dt)
	debug.profileend()
end

-- While nobody has said yet whether this player is new, they count as new.
local function hasToLearn(current: Drive): boolean
	local isNew = Players.LocalPlayer:GetAttribute(ROOKIE_ATTRIBUTE) ~= false
	return isNew and current.DrivenFor < LEARNING_SECONDS
end

-- What the button that helps a stuck car says, and whether it works now. A car
-- without an id is only there to test driving, and its driver helps it alone.
local function readHelp(model: Model): DrivingScreen.Help
	if model:GetAttribute("Uid") == nil then
		return { Text = "Upright", IsReady = true, IsWaiting = false }
	end
	local from = model:GetAttribute(VehicleSharedService.HelpAttribute)
	local carWait = if typeof(from) == "number" then from - workspace:GetServerTimeNow() else 0
	-- Unstuck goes to the server once in 60 seconds, whichever car it is for.
	local wait = math.max(carWait, askedAt + ASK_PAUSE - os.clock())
	if wait > 0 then
		return { Text = `Unstuck {math.ceil(wait)}`, IsReady = false, IsWaiting = true }
	end
	local isStuck = model:GetAttribute(VehicleSharedService.StuckAttribute) == true
	return { Text = "Unstuck", IsReady = isStuck, IsWaiting = false }
end

local function onPutUpright()
	local current = drive
	if not current or os.clock() - current.UprightAt < Upright.PauseSeconds then
		return
	end
	local uid = current.Model:GetAttribute("Uid")
	if typeof(uid) == "string" then
		if not readHelp(current.Model).IsReady then
			return
		end
		NetClientService:Fire("Unstuck", uid)
		askedAt = os.clock()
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
		isInSeatView(sitting.Camera:GetView() == "Seat")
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
	controls:OnPressed("PutUpright", onPutUpright)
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
		IsInSeatView = isInSeatView,
		Controls = controls,
		IsLearning = isLearning,
		IsTipped = isTipped,
		Help = help,
		Readings = readings,
		LastStop = lastStop,
		HasTestTools = hasTestTools,
		OnRowSize = function(size: Vector2)
			rowSize(size)
		end,
		Tyre = tyre,
		Settings = getSettings,
		Starter = starter,
		OnPickTyre = function(picked: GripCatalog.Tyre)
			tyre(picked)
		end,
		OnPickSettings = function(picked: DrivingAssists.Settings)
			pickedSettings(picked)
		end,
	})

	FriendCars.start()
	RunService.PreSimulation:Connect(step)
	SchedulerSharedService:Every("VehicleScreen", SCREEN_HZ, function()
		if drive then
			readings(drive.Runner:GetReadings())
			isTipped(Upright.isNeeded(drive.Model))
			isLearning(hasToLearn(drive))
			local new = readHelp(drive.Model)
			local old = help()
			if new.Text ~= old.Text or new.IsReady ~= old.IsReady then
				help(new)
			end
			lastStop(drive.StopMeter.LastStop)
		end
	end)
end

return Module
