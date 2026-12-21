--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const ChassisRunner = require("./ChassisRunner")
const DrivingAssists = require("./DrivingAssists")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const VehicleSharedService = require("./VehicleSharedService")

-- A parked car freezes after standing still this many seconds with nobody
-- within this many studs, so nobody can push it onto the lake.
const FREEZE_SECONDS = 10
const NEAR_DISTANCE = 30
-- Studs per second
const STILL_SPEED = 0.5
const PARKING_CHECK_HZ = 2

const PARKED_CONTROLS: DrivingAssists.Controls = {
	Throttle = 0,
	Brake = 0,
	Steer = 0,
	IsHandbrakeOn = true,
	GearChange = 0,
	IsSteerOnOff = false,
	IsPedalOnOff = false,
}
const PARKED_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = false,
	HasBrakeHelper = false,
}

type Car = {
	Model: Model,
	Block: BasePart,
	DriverSeat: Seat,
	Driver: Player?,
	-- Holds the car up while nobody drives it
	Runner: ChassisRunner.ChassisRunner,
	StillSeconds: number,
}

local Module = setmetatable({}, VehicleSharedService)

const cars: { Car } = {}
-- The parts that were made massless for a player's seat, to undo it.
const lightParts: { [Humanoid]: { BasePart }? } = {}

local function isAnyoneNear(position: Vector3): boolean
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character.PrimaryPart
		if root and (root.Position - position).Magnitude <= NEAR_DISTANCE then
			return true
		end
	end
	return false
end

-- A seated player weighs nothing, so a passenger never shifts the car's
-- weight. The car's own numbers count people.
local function setLight(humanoid: Humanoid)
	local parts = {}
	local character = humanoid.Parent
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") and not part.Massless then
				part.Massless = true
				table.insert(parts, part)
			end
		end
	end
	lightParts[humanoid] = parts
end

local function setHeavy(humanoid: Humanoid)
	local parts = lightParts[humanoid]
	if parts then
		for _, part in parts do
			part.Massless = false
		end
	end
	lightParts[humanoid] = nil
end

local function standBeside(humanoid: Humanoid, seat: Seat, model: Model)
	local character = humanoid.Parent
	if not (character and character:IsA("Model")) or humanoid.Health <= 0 then
		return
	end
	local frame = model:GetPivot()
	local side = if frame:PointToObjectSpace(seat.Position).X < 0 then -1 else 1
	local place = frame * CFrame.new(side * 5.5, 3.5, 0)
	character:PivotTo(CFrame.new(place.Position) * CFrame.Angles(0, math.rad(-90 * side), 0))
end

local function watchSeat(car: Car, seat: Seat)
	local prompt = seat:FindFirstChildOfClass("ProximityPrompt")
	local seated: Humanoid? = nil

	if prompt then
		prompt.Triggered:Connect(function(player: Player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and not humanoid.Sit and not seat.Occupant then
				car.Block.Anchored = false
				seat:Sit(humanoid)
			end
		end)
	end

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local left = seated
		local occupant = seat.Occupant
		seated = occupant
		if prompt then
			prompt.Enabled = occupant == nil
		end
		if left then
			setHeavy(left)
			standBeside(left, seat, car.Model)
		end
		if occupant then
			setLight(occupant)
		end

		if seat == car.DriverSeat then
			car.StillSeconds = 0
			car.Driver = if occupant and occupant.Parent
				then Players:GetPlayerFromCharacter(occupant.Parent)
				else nil
			car.Block.Anchored = false
			car.Block:SetNetworkOwner(car.Driver)
		end
	end)
end

--[[
	Takes a car model in the world into use: its seats, who owns its physics,
	and how it stands when nobody drives it.
]]
function Module:AddCar(model: Model)
	local block = model.PrimaryPart
	local driverSeat = model:FindFirstChild(VehicleSharedService.DriverSeat)
	assert(block, "A car needs its MassBlock as PrimaryPart")
	assert(driverSeat and driverSeat:IsA("Seat"), "A car needs a driver's seat")

	local car: Car = {
		Model = model,
		Block = block,
		DriverSeat = driverSeat,
		Driver = nil,
		Runner = ChassisRunner.new(model, Module:GetVehicle(model)),
		StillSeconds = 0,
	}
	table.insert(cars, car)
	for _, seat in model:GetChildren() do
		if seat:IsA("Seat") then
			watchSeat(car, seat)
		end
	end
	block:SetNetworkOwner(nil)
	model:AddTag(VehicleSharedService.Tag)
end

local function holdParkedCars(dt: number)
	for _, car in cars do
		if not car.Driver and not car.Block.Anchored then
			car.Runner:Step(PARKED_CONTROLS, PARKED_SETTINGS, "Winter", nil, dt)
		end
	end
end

local function freezeParkedCars(dt: number)
	for _, car in cars do
		if car.Driver then
			continue
		end
		if isAnyoneNear(car.Block.Position) then
			car.StillSeconds = 0
			car.Block.Anchored = false
		elseif car.Block.AssemblyLinearVelocity.Magnitude < STILL_SPEED then
			car.StillSeconds += dt
			if car.StillSeconds >= FREEZE_SECONDS then
				car.Block.Anchored = true
			end
		else
			car.StillSeconds = 0
		end
	end
end

function Module:Start()
	RunService.PreSimulation:Connect(holdParkedCars)
	SchedulerSharedService:Every("VehicleParking", PARKING_CHECK_HZ, freezeParkedCars)
end

return Module
