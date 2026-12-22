--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CarGuard = require("./CarGuard")
const ChassisRunner = require("./ChassisRunner")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const DriverInput = require("./ServerAuthority/DriverInput")
const SeatedBody = require("./SeatedBody")
const TowRope = require("./TowRope")
const Upright = require("./Upright")
const VehicleSharedService = require("./VehicleSharedService")
const VehicleTypes = require("./VehicleTypes")
const standBeside = require("./standBeside")

-- A parked car freezes after standing still this many seconds with nobody
-- within this many studs, so nobody can push it onto the lake.
const FREEZE_SECONDS = 10
const NEAR_DISTANCE = 30
-- Studs per second
const STILL_SPEED = 0.5
const PARKING_CHECK_HZ = 2
-- Studs that a player can have moved since their device triggered a prompt
const PROMPT_SLACK = 6
-- A driver sees somebody who gets out move later than the server does, so the
-- car stays open for them this much longer.
const OUTSIDE_SECONDS = 1
const LEAVER_CHECK_HZ = 2
const GUARD_HZ = 10
-- How long the server keeps a car that it had to put back, so the driver's
-- device sees where it is now before it moves it again
const HELD_SECONDS = 0.5

type Car = {
	Model: Model,
	Block: BasePart,
	DriverSeat: Seat,
	Vehicle: VehicleTypes.Vehicle,
	Driver: Player?,
	-- The car that pulls this one on a rope
	Tower: Car?,
	-- Holds the car up while no player's device moves it
	Runner: ChassisRunner.ChassisRunner,
	StillSeconds: number,
	-- While a player's device moves the car
	Guard: CarGuard.CarGuard?,
	HeldSeconds: number,
}

local Module = setmetatable({}, VehicleSharedService)

const cars: { Car } = {}
-- Everybody who got out, and for how many seconds they are outside their car
const leavers: { [SeatedBody.SeatedBody]: number } = {}

-- The player whose device moves the car: its driver, or the driver of the car
-- that pulls it. With Server Authority the server moves every car.
local function getOwner(car: Car): Player?
	if Module.HasServerAuthority or car.HeldSeconds > 0 then
		return nil
	end
	return if car.Tower then getOwner(car.Tower) else car.Driver
end

local function setOwner(car: Car)
	if Module.HasServerAuthority then
		return
	end
	local owner = getOwner(car)
	car.Block:SetNetworkOwner(owner)
	car.Guard = if owner then CarGuard.new(car.Model:GetPivot(), car.Vehicle.TopSpeed) else nil
end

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

-- Lets the car move, for its driver only. Roblox forgets who owns a part when
-- it is anchored, and gives it to the nearest player once it isn't.
local function wake(car: Car)
	if not car.Block:IsDescendantOf(workspace) then
		return
	end
	car.StillSeconds = 0
	car.Block.Anchored = false
	setOwner(car)
	-- Two cars on one rope belong to one player.
	for _, other in cars do
		if other.Tower == car then
			wake(other)
		end
	end
end

local function watchSeat(car: Car, seat: Seat)
	local prompt = seat:FindFirstChildOfClass("ProximityPrompt")
	local seated: Humanoid? = nil
	local body: SeatedBody.SeatedBody? = nil

	if prompt then
		prompt.Triggered:Connect(function(player: Player)
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = humanoid and humanoid.RootPart
			if not (humanoid and root) or humanoid.Health <= 0 or humanoid.Sit then
				return
			end
			local distance = (root.Position - seat.Position).Magnitude
			if seat.Occupant or distance > prompt.MaxActivationDistance + PROMPT_SLACK then
				return
			end
			wake(car)
			seat:Sit(humanoid)
		end)
	end

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seat.Occupant
		if occupant == seated then
			return
		end
		if seated and Module.HasServerAuthority then
			standBeside(seated, seat)
		end
		seated = occupant
		if prompt then
			prompt.Enabled = occupant == nil
		end
		if body then
			body:GetUp()
			leavers[body] = 0
		end
		local character = if occupant then occupant:FindFirstAncestorOfClass("Model") else nil
		body = if character then SeatedBody.new(character, car.Model) else nil

		if seat == car.DriverSeat then
			car.Driver = if character then Players:GetPlayerFromCharacter(character) else nil
		end
		-- A passenger's body is part of the car too, and brings its own owner.
		wake(car)
	end)
end

--[[
	Takes a car model in the world into use: its seats, who owns its physics,
	and how it stands when nobody drives it.
]]
function Module:AddCar(model: Model)
	local vehicle = Module:GetVehicle(model)
	local block = model.PrimaryPart
	local driverSeat = model:FindFirstChild(VehicleSharedService.DriverSeat)
	assert(vehicle, "A car needs the name of a registered vehicle")
	assert(block, "A car needs its MassBlock as PrimaryPart")
	assert(driverSeat and driverSeat:IsA("Seat"), "A car needs a driver's seat")

	local car: Car = {
		Model = model,
		Block = block,
		DriverSeat = driverSeat,
		Vehicle = vehicle,
		Driver = nil,
		Tower = nil,
		Runner = ChassisRunner.new(model, vehicle),
		StillSeconds = 0,
		Guard = nil,
		HeldSeconds = 0,
	}
	car.Runner:Reset()
	table.insert(cars, car)
	for _, seat in model:GetChildren() do
		if seat:IsA("Seat") then
			watchSeat(car, seat)
		end
	end
	setOwner(car)
	model:AddTag(Module.Tag)

	-- A car that falls off the world loses its parts and leaves an empty model.
	block.AncestryChanged:Connect(function()
		local index = table.find(cars, car)
		if index and not block:IsDescendantOf(workspace) then
			table.remove(cars, index)
			model:Destroy()
		end
	end)
end

local function getCar(model: Model): Car
	for _, car in cars do
		if car.Model == model then
			return car
		end
	end
	error("The model is no car in use: " .. model:GetFullName())
end

-- Ties a rope from the first car's tail to the second one's nose.
function Module:Tow(tower: Model, towed: Model)
	local pulling, pulled = getCar(tower), getCar(towed)
	TowRope.tie(tower, towed)
	pulled.Tower = pulling
	wake(pulled)
end

local function holdCars(dt: number)
	debug.profilebegin("VehicleServer")
	for _, car in cars do
		if not getOwner(car) and not car.Block.Anchored then
			car.Runner:Hold(dt)
		end
	end
	debug.profileend()
end

-- Puts back a car that its driver's device moved in a way that no car can.
local function guardCars(dt: number)
	for _, car in cars do
		if car.HeldSeconds > 0 then
			car.HeldSeconds -= dt
			if car.HeldSeconds <= 0 then
				wake(car)
			end
			continue
		end
		local guard, block = car.Guard, car.Block
		if
			guard
			and not guard:Check(
				car.Model:GetPivot(),
				block.AssemblyLinearVelocity,
				block.AssemblyAngularVelocity,
				dt
			)
		then
			car.HeldSeconds = HELD_SECONDS
			wake(car)
			Upright.set(car.Model, guard.GoodFrame)
		end
	end
end

local function freezeParkedCars(dt: number)
	for _, car in cars do
		if car.Driver or (car.Tower and car.Tower.Driver) then
			continue
		end
		if isAnyoneNear(car.Block.Position) then
			if car.Block.Anchored then
				wake(car)
			end
			car.StillSeconds = 0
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

local function letGoOfLeavers(dt: number)
	for body, seconds in leavers do
		if body:IsInside() then
			leavers[body] = 0
		elseif seconds + dt < OUTSIDE_SECONDS then
			leavers[body] = seconds + dt
		else
			body:Destroy()
			leavers[body] = nil
		end
	end
end

local function letOut(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
end

function Module:Start()
	if Module.HasServerAuthority then
		local function welcome(player: Player)
			DriverInput.addPlayer(player, letOut)
		end
		Players.PlayerAdded:Connect(welcome)
		for _, player in Players:GetPlayers() do
			welcome(player)
		end
	else
		RunService.PreSimulation:Connect(holdCars)
		SchedulerSharedService:Every("VehicleGuard", GUARD_HZ, guardCars)
	end
	SchedulerSharedService:Every("VehicleParking", PARKING_CHECK_HZ, freezeParkedCars)
	SchedulerSharedService:Every("VehicleLeavers", LEAVER_CHECK_HZ, letGoOfLeavers)
end

return Module
