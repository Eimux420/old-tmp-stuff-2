--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CarGuard = require("./CarGuard")
const ChassisRunner = require("./ChassisRunner")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeatedBody = require("./SeatedBody")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const ServerCar = require("./ServerCar")
const TowRope = require("./TowRope")
const Upright = require("./Upright")
const VehicleSharedService = require("./VehicleSharedService")
const findSitter = require("./findSitter")

-- A parked car freezes after standing still this many seconds with nobody
-- within this many studs, so nobody can push it onto the lake.
const FREEZE_SECONDS = 10
const NEAR_DISTANCE = 30
-- Studs per second
const STILL_SPEED = 0.5
const PARKING_CHECK_HZ = 2
-- A driver sees somebody who gets out move later than the server does, so the
-- car stays open for them this much longer.
const OUTSIDE_SECONDS = 1
const LEAVER_CHECK_HZ = 2
const GUARD_HZ = 10
-- How long the server keeps a car that it had to put back, so the driver's
-- device sees where it is now before it moves it again
const HELD_SECONDS = 0.5
-- News from the driver's device can still move the car after the server took it
-- over. Without this, a cheat could move it and get out in the same moment.
const WATCH_SECONDS = 0.5

type Car = ServerCar.ServerCar

local Module = setmetatable({}, VehicleSharedService)

-- A car was taken into use.
Module.CarAdded = Signal.new() :: Signal.Signal<Model>

const cars: { Car } = {}
-- Everybody who got out, and for how many seconds they are outside their car
const leavers: { [SeatedBody.SeatedBody]: number } = {}
-- Whom the server let into each seat. A hacked device can sit down by itself in
-- any seat of the map, and the server hears of it as if that were fine.
const guests: { [Seat]: Humanoid? } = {}
local isHoldingCars = false

-- A car that Put brought, by its uid
type Placed = { Name: string, Place: CFrame, Model: Model? }

const builders: { [string]: (() -> Model)? } = {}
const placed: { [string]: Placed? } = {}

local function setOwner(car: Car)
	local owner = ServerCar.getOwner(car)
	-- Even when it is the same player: a passenger's body is part of the car
	-- too, and brings its own owner.
	car.Block:SetNetworkOwner(owner)
	car.Owner = owner
	if owner then
		car.Guard = car.Guard or CarGuard.new(car.Model:GetPivot(), car.Vehicle.TopSpeed)
		car.WatchSeconds = WATCH_SECONDS
	end
end

--[[
	Puts a car back when a player's device moved it in a way that no car can, dt
	seconds after the last check. The other cars on its tow rope go back too, or
	the rope would yank them together.
]]
local function checkCar(car: Car, dt: number)
	if ServerCar.isInOrder(car, dt) then
		return
	end
	local front = ServerCar.getFront(car)
	front.HeldSeconds = HELD_SECONDS
	for _, other in cars do
		local otherGuard = other.Guard
		if otherGuard and ServerCar.getFront(other) == front then
			setOwner(other)
			Upright.set(other.Model, otherGuard.GoodFrame)
			other.Guard = CarGuard.new(other.Model:GetPivot(), other.Vehicle.TopSpeed)
		end
	end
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
	if car.IsHeld or not car.Block:IsDescendantOf(workspace) then
		return
	end
	car.StillSeconds = 0
	car.Block.Anchored = false
	setOwner(car)
	-- All cars on one tow rope belong to one player.
	for _, other in cars do
		if other.TowCar == car then
			wake(other)
		end
	end
end

-- A character without a player is the server's own, so nobody has to let it in.
local function isLetIn(seat: Seat, occupant: Humanoid): boolean
	local character = occupant:FindFirstAncestorOfClass("Model")
	return guests[seat] == occupant
		or not character
		or not Players:GetPlayerFromCharacter(character)
end

-- A seat that loses somebody in the same step in which they sat down never takes
-- anybody again, so this waits for the next one.
local function throwOut(seat: Seat, occupant: Humanoid)
	task.delay(0, function()
		local weld = seat:FindFirstChild("SeatWeld")
		if weld and seat.Occupant == occupant then
			weld:Destroy()
		end
	end)
end

local function watchSeat(car: Car, seat: Seat)
	local prompt = seat:FindFirstChildOfClass("ProximityPrompt")
	local seated: Humanoid? = nil
	local body: SeatedBody.SeatedBody? = nil

	if prompt then
		prompt.Triggered:Connect(function(player: Player)
			local humanoid = findSitter(player, seat, prompt)
			if humanoid then
				wake(car)
				Module:LetIn(seat, humanoid)
				seat:Sit(humanoid)
			end
		end)
	end

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seat.Occupant
		if occupant and occupant ~= seated and not isLetIn(seat, occupant) then
			throwOut(seat, occupant)
			occupant = nil
		end
		if occupant == seated then
			return
		end
		if seated and guests[seat] == seated then
			guests[seat] = nil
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
		wake(car)
	end)
	seat.Destroying:Connect(function()
		guests[seat] = nil
		if body then
			body:GetUp()
			leavers[body] = 0
			body = nil
		end
	end)
end

local function untie(towed: Car)
	local towCar = towed.TowCar
	if towCar then
		TowRope.untie(towCar.Model, towed.Model)
		towed.TowCar = nil
		wake(towed)
	end
end

local function removeCar(car: Car)
	local index = table.find(cars, car)
	if not index then
		return
	end
	table.remove(cars, index)
	for _, other in cars do
		if other.TowCar == car then
			untie(other)
		end
	end
	car.Model:Destroy()
end

--[[
	Lets a player sit down in a car's seat. The server says it right before it
	seats them, and throws out every player it did not let in.
]]
function Module:LetIn(seat: Seat, humanoid: Humanoid)
	guests[seat] = humanoid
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
		TowCar = nil,
		Runner = ChassisRunner.new(model, vehicle),
		StillSeconds = 0,
		IsHeld = false,
		Owner = nil,
		Guard = nil,
		WatchSeconds = 0,
		HeldSeconds = 0,
	}
	table.insert(cars, car)
	for _, seat in model:GetChildren() do
		if seat:IsA("Seat") then
			watchSeat(car, seat)
		end
	end
	setOwner(car)
	if isHoldingCars then
		ServerCar.hold(car)
	end

	-- A car that falls off the world loses its parts and leaves an empty model.
	block.AncestryChanged:Connect(function()
		if not block:IsDescendantOf(workspace) then
			removeCar(car)
		end
	end)
	Module.CarAdded:Fire(model)
end

--[[
	Sets who builds the cars of this name, for Put.
]]
function Module:SetModel(name: string, build: () -> Model)
	builders[name] = build
end

local function putBack(uid: string)
	local parked = placed[uid]
	if parked == nil then
		return
	end
	local build = builders[parked.Name] :: () -> Model
	local model = build()
	model:SetAttribute("Uid", uid)
	model:PivotTo(parked.Place)
	parked.Model = model
	model.Parent = workspace
	Module:AddCar(model)
	model.Destroying:Once(function()
		-- Later, because others still take leave of the old one
		task.defer(function()
			if placed[uid] == parked and parked.Model == model then
				putBack(uid)
			end
		end)
	end)
end

--[[
	Puts a new car into the world and takes it into use. uid is its id in the
	farm's record, and the model has it in the attribute Uid. place is on the
	ground under the car's middle. A car that falls off the world comes back
	there.

		VehicleServerService:Put("Valko", vanId, place)
]]
function Module:Put(name: string, uid: string, place: CFrame): Model
	assert(builders[name], `nobody builds a {name}`)
	assert(placed[uid] == nil, `the car {uid} is there already`)
	local parked: Placed = { Name = name, Place = place, Model = nil }
	placed[uid] = parked
	putBack(uid)
	return parked.Model :: Model
end

--[[
	Takes a car that Put brought out of the world for good.
]]
function Module:TakeAway(uid: string)
	local parked = placed[uid]
	placed[uid] = nil
	if parked and parked.Model then
		parked.Model:Destroy()
	end
end

-- Every car in the world that was taken into use.
function Module:GetCars(): { Model }
	local models: { Model } = {}
	for _, car in cars do
		table.insert(models, car.Model)
	end
	return models
end

--[[
	Stops every car where it stands. Nobody can drive one, and the server may
	move it, until LetGoOfCars hands them back at rest.
]]
function Module:HoldCars()
	isHoldingCars = true
	for _, car in cars do
		ServerCar.hold(car)
	end
end

function Module:LetGoOfCars()
	isHoldingCars = false
	for _, car in cars do
		if car.IsHeld then
			ServerCar.letGo(car)
			wake(car)
		end
	end
end

local function getCar(model: Model): Car
	for _, car in cars do
		if car.Model == model then
			return car
		end
	end
	error("The model is no car in use: " .. model:GetFullName())
end

--[[
	Sets a car that Put brought down at another place, at rest and with all that is
	fixed to it. Answers whether it did: it does nothing while somebody sits in it.
]]
function Module:Move(uid: string, place: CFrame): boolean
	local parked = placed[uid]
	local model = if parked then parked.Model else nil
	if model == nil or model.Parent == nil then
		return false
	end
	for _, seat in model:GetChildren() do
		if seat:IsA("Seat") and seat.Occupant then
			return false
		end
	end
	Module:Untie(model)
	local car = getCar(model)
	local wasHeld = car.IsHeld
	ServerCar.hold(car)
	model:PivotTo(place)
	if not wasHeld then
		ServerCar.letGo(car)
		wake(car)
		-- News from the device of whoever drove it last can still come, and would
		-- take it back there.
		car.Guard = CarGuard.new(model:GetPivot(), car.Vehicle.TopSpeed)
		car.WatchSeconds = WATCH_SECONDS
	end
	return true
end

-- Ties a rope from the first car's tail to the second one's nose.
function Module:Tow(towCar: Model, towed: Model)
	local pulling, pulled = getCar(towCar), getCar(towed)
	assert(not pulled.TowCar, "A car hangs on one tow rope at most")
	assert(ServerCar.getFront(pulling) ~= pulled, "A car can't hang on a car that it pulls")
	assert(not TowRope.getTowed(towCar), "A car pulls one car at most")
	TowRope.tie(towCar, towed)
	pulled.TowCar = pulling
	wake(pulled)
end

-- Takes a car off every tow rope that it hangs on or pulls with.
function Module:Untie(model: Model)
	local car = getCar(model)
	untie(car)
	for _, other in cars do
		if other.TowCar == car then
			untie(other)
		end
	end
end

local function holdCars(dt: number)
	debug.profilebegin("VehicleServer")
	for _, car in cars do
		if not car.Owner and not car.Block.Anchored then
			car.Runner:Hold(dt)
		end
	end
	debug.profileend()
end

local function guardCars(dt: number)
	for _, car in cars do
		checkCar(car, dt)
		if car.HeldSeconds > 0 then
			car.HeldSeconds -= dt
			if car.HeldSeconds <= 0 then
				wake(car)
			end
		elseif not car.Owner then
			car.WatchSeconds -= dt
			if car.WatchSeconds <= 0 then
				car.Guard = nil
			end
		end
	end
end

local function freezeParkedCars(dt: number)
	for _, car in cars do
		if car.Driver or car.IsHeld or ServerCar.getFront(car).Driver then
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

function Module:Start()
	RunService.PreSimulation:Connect(holdCars)
	SchedulerSharedService:Every("VehicleGuard", GUARD_HZ, guardCars)
	SchedulerSharedService:Every("VehicleParking", PARKING_CHECK_HZ, freezeParkedCars)
	SchedulerSharedService:Every("VehicleLeavers", LEAVER_CHECK_HZ, letGoOfLeavers)
end

return Module
