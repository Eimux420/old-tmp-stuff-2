--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const ChassisRunner = require("../ChassisRunner")
const DriverInput = require("./DriverInput")
const Upright = require("../Upright")
const VehicleSharedService = require("../VehicleSharedService")

-- What the driver of a car does, on the car's model. The server writes it for
-- every car, so a device can also work out the cars of other players.
const DRIVER_ID = "DriverId"
const PEDALS = "Pedals"
const SETUP = "Setup"
-- How much of the driver's shifting and putting upright the car has followed
const FOLLOWED = "Followed"
const UPRIGHT_AT = "UprightAt"

-- In Studio the server and the device share one MicroProfiler.
const PROFILE = if RunService:IsServer() then "VehicleServer" else "VehicleDevice"

const NOBODY = 0
const UPRIGHT_PAUSE = 2

type Car = {
	Block: BasePart,
	DriverSeat: Seat,
	Runner: ChassisRunner.ChassisRunner,
}

--[[
	Drives every car in Roblox's own simulation, for a place where the server
	owns all physics (Workspace.AuthorityMode is Server). The server and the
	devices run the same steps. A device runs them a little ahead of the server
	for its own car, and once more from the server's state when the two
	disagree. So nothing in a step may live in a table here: all of it is on the
	car.
]]
local Module = {}

const isServer = RunService:IsServer()
const cars: { [Model]: Car } = {}

local function getPlayer(seat: Seat): Player?
	local occupant = seat.Occupant
	if not occupant then
		return nil
	end
	for _, player in Players:GetPlayers() do
		if player.Character == occupant.Parent then
			return player
		end
	end
	return nil
end

-- Puts what this player does in this step on the car. Answers how many gears
-- they shifted up.
local function follow(model: Model, car: Car, player: Player?): number
	local reading = if player then DriverInput.read(player) else nil
	local id = if player and reading then player.UserId else NOBODY
	local isNew = id ~= model:GetAttribute(DRIVER_ID)
	if isNew then
		model:SetAttribute(DRIVER_ID, id)
	end
	if not reading then
		return 0
	end

	model:SetAttribute(PEDALS, reading.Pedals)
	model:SetAttribute(SETUP, reading.Setup)
	local followed = Vector2.new(reading.Shifts, reading.Uprights)
	local before = model:GetAttribute(FOLLOWED) :: Vector2?
	model:SetAttribute(FOLLOWED, followed)
	if isNew or not before then
		car.Runner:Reset()
		return 0
	end
	local uprightAt = (model:GetAttribute(UPRIGHT_AT) :: number?) or -UPRIGHT_PAUSE
	if followed.Y > before.Y and time() - uprightAt >= UPRIGHT_PAUSE then
		if Upright.help(model) then
			model:SetAttribute(UPRIGHT_AT, time())
		end
	end
	return followed.X - before.X
end

local function stepCar(model: Model, car: Car, dt: number)
	local player = getPlayer(car.DriverSeat)
	local shifts = 0
	if isServer or player == Players.LocalPlayer then
		shifts = follow(model, car, player)
	end

	local pedals = model:GetAttribute(PEDALS) :: Vector3?
	local setup = model:GetAttribute(SETUP) :: number?
	local id = model:GetAttribute(DRIVER_ID)
	if id == nil or id == NOBODY or not (pedals and setup) then
		car.Runner:Hold(dt)
		return
	end
	local wishes = DriverInput.unpack(pedals, setup)
	wishes.Controls.GearChange = shifts
	car.Runner:Step({
		Controls = wishes.Controls,
		Settings = wishes.Settings,
		Road = VehicleSharedService:FindRoad(car.Block.Position),
	}, wishes.Tyre, dt)
end

local function step(dt: number)
	debug.profilebegin(PROFILE)
	for model, car in cars do
		local isKnown = isServer
			or RunService:GetPredictionStatus(car.Block) ~= Enum.PredictionStatus.None
		if isKnown and not car.Block.Anchored then
			stepCar(model, car, dt)
		end
	end
	debug.profileend()
end

local function addCarAsync(item: Instance)
	if not item:IsA("Model") then
		return
	end
	local block = item:WaitForChild("MassBlock") :: BasePart
	local driverSeat = item:WaitForChild(VehicleSharedService.DriverSeat) :: Seat
	local vehicle = VehicleSharedService:GetVehicle(item)
	if vehicle and item:IsDescendantOf(workspace) then
		cars[item] = {
			Block = block,
			DriverSeat = driverSeat,
			Runner = ChassisRunner.new(item, vehicle),
		}
	end
end

-- The runner of a car, for what it shows, or nil for a car that isn't here.
function Module:GetRunner(model: Model): ChassisRunner.ChassisRunner?
	local car = cars[model]
	return if car then car.Runner else nil
end

function Module:Start()
	if not VehicleSharedService.HasServerAuthority then
		return
	end
	const tag = VehicleSharedService.Tag
	CollectionService:GetInstanceAddedSignal(tag):Connect(addCarAsync)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(item: Instance)
		cars[item :: Model] = nil
	end)
	for _, item in CollectionService:GetTagged(tag) do
		task.spawn(addCarAsync, item)
	end
	RunService:BindToSimulation(step, Enum.StepFrequency.Hz60)
end

return Module
