--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ProximityPromptService = game:GetService("ProximityPromptService")
const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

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
const VehicleSharedService = require("./VehicleSharedService")
const VehicleTypes = require("./VehicleTypes")
const WheelRig = require("./WheelRig")

const source = Vide.source

const TOUCH_SETTINGS: DrivingAssists.Settings = {
	Steering = "Strong",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}
const DESK_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = false,
	HasBrakeHelper = false,
}
const NO_READINGS: VehicleTypes.Readings = { Speed = 0, Rpm = 0, Gear = 0, Wheels = {} }

const SCREEN_HZ = 15
const KMH_PER_STUD = 0.28 * 3.6
-- Studs the car is lifted when it is put back on its wheels
const UPRIGHT_LIFT = 3

type Drive = {
	Model: Model,
	Block: BasePart,
	Humanoid: Humanoid,
	Runner: ChassisRunner.ChassisRunner,
	Rig: WheelRig.WheelRig,
	Camera: DrivingCamera.DrivingCamera,
	StopMeter: StopMeter.State,
	HadTouchControls: boolean,
}

--[[
	Drives the car whose driver's seat this player sits in. The driver's device
	owns the car's physics, so it runs the whole chassis itself.
]]
local Module = setmetatable({}, VehicleSharedService)

local controls: DrivingControls.DrivingControls
local drive: Drive? = nil
local findRoad: ((position: Vector3) -> Vector3?)? = nil
-- Whether prompts were on when this player sat down, or nil outside a car.
local hadPrompts: boolean? = nil

const isDriving = source(false)
const readings = source(NO_READINGS)
-- Metres that the last stop from 50 km/h took
const lastStop = source(nil :: number?)
const tyre = source("Winter" :: GripCatalog.Tyre)
-- What the player picked, or nil for what suits their controls.
const pickedSettings = source(nil :: DrivingAssists.Settings?)

local function getSettings(): DrivingAssists.Settings
	return pickedSettings() or if ScreenFacts.isTouch() then TOUCH_SETTINGS else DESK_SETTINGS
end

--[[
	Tells the strong steering assist which way the road goes at a place, or nil
	where there is none.
]]
function Module:SetRoadFinder(finder: (position: Vector3) -> Vector3?)
	findRoad = finder
end

local function stopDriving()
	local ended = drive
	if not ended then
		return
	end
	drive = nil
	isDriving(false)
	controls:SetEnabled(false)
	ended.Runner:Stop()
	ended.Camera:Destroy()
	ended.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	GuiService.TouchControlsEnabled = ended.HadTouchControls
end

local function startDriving(model: Model, humanoid: Humanoid)
	local block = model.PrimaryPart
	assert(block, "A car needs its MassBlock as PrimaryPart")
	local vehicle = Module:GetVehicle(model)
	drive = {
		Model = model,
		Block = block,
		Humanoid = humanoid,
		Runner = ChassisRunner.new(model, vehicle),
		Rig = WheelRig.new(model),
		Camera = DrivingCamera.new(model, block, vehicle),
		StopMeter = StopMeter.newState(),
		HadTouchControls = GuiService.TouchControlsEnabled,
	}
	-- A jump throws a seated player out of the seat.
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	GuiService.TouchControlsEnabled = false
	controls:SetEnabled(true)
	isDriving(true)
end

local function leaveCar()
	stopDriving()
	if hadPrompts ~= nil then
		ProximityPromptService.Enabled = hadPrompts
		hadPrompts = nil
	end
end

local function onSeated(humanoid: Humanoid, isSeated: boolean, seat: Instance?)
	leaveCar()
	local model = if isSeated and seat then seat:FindFirstAncestorOfClass("Model") else nil
	if not (seat and model and model:HasTag(VehicleSharedService.Tag)) then
		return
	end

	-- The prompts of the car's other seats would cover the road, and they
	-- take the key that shifts up.
	hadPrompts = ProximityPromptService.Enabled
	ProximityPromptService.Enabled = false
	if seat.Name == VehicleSharedService.DriverSeat then
		startDriving(model, humanoid)
	end
end

local function watchCharacterAsync(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 30)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.Seated:Connect(function(isSeated: boolean, seat: Instance?)
			onSeated(humanoid, isSeated, seat)
		end)
		humanoid.Died:Connect(leaveCar)
	end
end

local function step(dt: number)
	local current = drive
	if not current then
		return
	end
	debug.profilebegin("VehicleChassis")
	local runner = current.Runner
	local road = if findRoad then findRoad(current.Block.Position) else nil
	local driver = controls:Read()
	runner:Step(driver, getSettings(), tyre(), road, dt)
	current.Rig:Update(runner.Contacts, runner.Wheels, runner.Spins, dt)
	local speed = current.Block.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD
	current.StopMeter = StopMeter.step(current.StopMeter, speed, driver.Brake > 0, dt)
	debug.profileend()
end

-- Puts a car that lies on its side or its roof back on its wheels.
local function putUpright()
	local current = drive
	if not current then
		return
	end
	local pivot = current.Model:GetPivot()
	local ahead = pivot.LookVector * Vector3.new(1, 0, 1)
	local level = if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zAxis
	current.Model:PivotTo(CFrame.lookAlong(pivot.Position + Vector3.new(0, UPRIGHT_LIFT, 0), level))
	current.Block.AssemblyLinearVelocity = Vector3.zero
	current.Block.AssemblyAngularVelocity = Vector3.zero
end

local function switchView()
	local current = drive
	if current then
		current.Camera:SwitchView()
	end
end

local function leave()
	local current = drive
	if current then
		current.Humanoid.Sit = false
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
			readings(drive.Runner:GetReadings())
			lastStop(drive.StopMeter.LastStop)
		end
	end)
end

return Module
