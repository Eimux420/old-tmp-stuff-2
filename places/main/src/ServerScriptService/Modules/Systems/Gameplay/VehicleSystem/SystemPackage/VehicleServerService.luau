--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CarDoors = require("./CarDoors")
const CarGuard = require("./CarGuard")
const ChassisRunner = require("./ChassisRunner")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeatedBody = require("./SeatedBody")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const ServerCar = require("./ServerCar")
const StuckWatch = require("./StuckWatch")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const TowRope = require("./TowRope")
const Upright = require("./Upright")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)
const VehicleSharedService = require("./VehicleSharedService")

-- A parked car freezes after standing still this many seconds, so nobody can
-- push it onto the lake.
const FREEZE_SECONDS = 1
-- A loose car has its brakes on. One that still moves after this many seconds is
-- being pushed by somebody on foot.
const MOST_LOOSE_SECONDS = 3
-- Studs per second. Nobody walks faster, and a car that rolls on after its driver
-- jumped out does.
const MOST_PUSHING_SPEED = 20
-- Studs from which a car that gives gas can already lean on a parked one
const LEANING_DISTANCE = 30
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

-- Studs from which a player can sit down
const SEAT_REACH = 9
-- Studs that the driver's seat counts as nearer than it is
const DRIVER_SEAT_WEIGHT = -0.5
-- Seconds that a door needs until somebody fits through, and how long it is open
-- for whoever gets in and whoever got out
const DOOR_SECONDS = 0.35
const IN_SECONDS = 0.7
const OUT_SECONDS = 1
const STUCK_LOOKS_HZ = 5
-- Seconds until the same car can be helped again (file 01, section 9.2)
const HELP_PAUSE = 60
-- At most so many seconds a device loads the map where a helped car comes to
const STREAM_SECONDS = 5
-- Who came a bit earlier than that by the server's clock
const HELP_SLACK = 1
-- A driver's press needs a moment to come here, and a rocking car can count as
-- free by then. Their one message in 60 seconds must not be lost for that.
const STUCK_SLACK = 2
-- Studs to the side that a car can roll while the server keeps it after a help
const HELP_ROLL = 6

const FLAT = Vector3.new(1, 0, 1)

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
local seatCount = 0
local readGas: ((model: Model) -> number?)? = nil
local findRoadPlace: ((model: Model) -> CFrame?)? = nil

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

-- Sets a car on its wheels at a place that its driver's device didn't choose. The
-- car at the front of its rope has to be kept by the server already.
local function putDown(car: Car, frame: CFrame)
	setOwner(car)
	Upright.set(car.Model, frame)
	car.Guard = CarGuard.new(car.Model:GetPivot(), car.Vehicle.TopSpeed)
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
			putDown(other, otherGuard.GoodFrame)
		end
	end
end

-- Lets the car move, for its driver only. Roblox forgets who owns a part when
-- it is anchored, and gives it to the nearest player once it isn't.
local function wake(car: Car)
	if car.IsHeld or not car.Block:IsDescendantOf(workspace) then
		return
	end
	car.StillSeconds = 0
	car.LooseSeconds = 0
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

-- The button of a seat, or nil for a seat that says nothing about itself.
local function newSeatUse(
	id: string,
	car: Car,
	seat: Seat,
	sit: (player: Player) -> ()
): UseSharedService.Use?
	local names = VehicleSharedService.SeatAttributes
	local action, thing = seat:GetAttribute(names.Action), seat:GetAttribute(names.Thing)
	if typeof(action) ~= "string" then
		return nil
	end
	local uid = car.Model:GetAttribute("Uid")
	return {
		Id = id,
		FarmId = if typeof(uid) == "string" then ThingId.farmOf(uid) else nil,
		At = seat :: BasePart,
		Text = action,
		Note = if typeof(thing) == "string" then thing else nil,
		Reach = SEAT_REACH,
		OnUse = sit,
		-- In front of the nose the middle seat is nearer by a hair.
		Weight = if seat == car.DriverSeat then DRIVER_SEAT_WEIGHT else nil,
	}
end

local function watchSeat(car: Car, seat: Seat)
	local seated: Humanoid? = nil
	local body: SeatedBody.SeatedBody? = nil
	const door = CarDoors.find(seat, car.Block)

	local function sitDown(player: Player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		-- While the door opened they may have died, sat down elsewhere or taken
		-- something in their hands, and the car may be gone.
		local canSit = UseServerService:GetState(player) == "Walking"
			and seat:IsDescendantOf(workspace)
		if humanoid and canSit and seat.Occupant == nil then
			wake(car)
			Module:LetIn(seat, humanoid)
			seat:Sit(humanoid)
		end
	end

	seatCount += 1
	local use = newSeatUse(`seat{seatCount}`, car, seat, function(player: Player)
		if door == nil then
			sitDown(player)
		elseif seat.Occupant == nil then
			CarDoors.openFor(door, IN_SECONDS)
			task.delay(DOOR_SECONDS, sitDown, player)
		end
	end)
	if use then
		UseServerService:Add(use)
	end

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seat.Occupant
		if occupant and occupant ~= seated and not isLetIn(seat, occupant) then
			throwOut(seat, occupant)
			occupant = nil
		end
		if occupant == seated then
			-- Roblox gave the car to the device of whoever sat down uninvited, and it
			-- would keep it.
			wake(car)
			return
		end
		if seated and guests[seat] == seated then
			guests[seat] = nil
		end
		if seated and door then
			CarDoors.openFor(door, OUT_SECONDS)
		end
		seated = occupant
		if use and occupant then
			UseServerService:Remove(use.Id)
		elseif use and seat.Parent and not seat:HasTag(UseSharedService.Tag) then
			UseServerService:Add(use)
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
		if not car.Driver and ServerCar.isStill(car) then
			-- Whoever got out stands right beside it, so it doesn't wait.
			car.StillSeconds = FREEZE_SECONDS
		end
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
		LooseSeconds = 0,
		IsHeld = false,
		Owner = nil,
		Guard = nil,
		WatchSeconds = 0,
		HeldSeconds = 0,
		HelpedTo = nil,
		Stuck = StuckWatch.new(),
		StuckAt = -math.huge,
	}
	table.insert(cars, car)
	model:AddTag(Module.Tag)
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
	Shows everybody how far a driver turns the front wheels, from -1 (left) to 1
	(right). It only moves the wheels that players see.
]]
function Module:SetSteer(model: Model, steer: number)
	model:SetAttribute(Module.SteerAttribute, math.clamp(steer, -1, 1))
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

-- The car with this id that Put brought, or nil while there is none.
function Module:Find(uid: string): Model?
	local parked = placed[uid]
	return if parked then parked.Model else nil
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

--[[
	Tells how much gas a car's driver gives, from 0 to 1, or nil for a car
	without an engine of its own.
]]
function Module:SetGasReader(reader: (model: Model) -> number?)
	readGas = reader
end

--[[
	Tells where on the nearest road a stuck car can stand, or nil for a car that
	has to stay. Without it a stuck car is set on its wheels where it is.
]]
function Module:SetRoadPlaceFinder(finder: (model: Model) -> CFrame?)
	findRoadPlace = finder
end

-- Asks for the map around a place on the device of everybody who sits in a car.
local function loadAround(model: Model, place: Vector3)
	if not workspace.StreamingEnabled then
		return
	end
	for _, seat in model:GetChildren() do
		local occupant = if seat:IsA("Seat") then seat.Occupant else nil
		local player = if occupant then Players:GetPlayerFromCharacter(occupant.Parent) else nil
		if player then
			task.spawn(function()
				pcall(player.RequestStreamAroundAsync, player, place, STREAM_SECONDS)
			end)
		end
	end
end

--[[
	Helps a car that is stuck, for its driver: it stands on its wheels again, on
	the nearest road if it can come there. Answers whether it did.
]]
function Module:Help(player: Player, uid: string): boolean
	local now = workspace:GetServerTimeNow()
	for _, car in cars do
		local model = car.Model
		if car.Driver ~= player or model:GetAttribute("Uid") ~= uid or car.IsHeld then
			continue
		end
		local from = model:GetAttribute(VehicleSharedService.HelpAttribute)
		local isTooSoon = typeof(from) == "number" and now < from - HELP_SLACK
		if isTooSoon or os.clock() - car.StuckAt > STUCK_SLACK then
			return false
		end
		-- A rope would pull the car right back, or the other one with it.
		Module:Untie(model)
		car.HeldSeconds = HELD_SECONDS
		local road = if findRoadPlace then findRoadPlace(model) else nil
		local place = road or model:GetPivot()
		if road then
			-- It can be far away, and their devices only know the map around them.
			loadAround(model, road.Position)
		end
		putDown(car, place)
		car.HelpedTo = place
		car.Stuck = StuckWatch.new()
		car.StuckAt = -math.huge
		model:SetAttribute(VehicleSharedService.StuckAttribute, nil)
		model:SetAttribute(VehicleSharedService.HelpAttribute, now + HELP_PAUSE)
		return true
	end
	return false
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
			-- The last news from the driver's device can take it back into the ditch.
			local place = car.HelpedTo
			local offset = if place then car.Model:GetPivot().Position - place.Position else nil
			if place and offset and (offset * FLAT).Magnitude > HELP_ROLL then
				putDown(car, place)
			end
			car.HeldSeconds -= dt
			if car.HeldSeconds <= 0 then
				car.HelpedTo = nil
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

local function lookForStuckCars(dt: number)
	for _, car in cars do
		local isStuck = false
		if car.Driver and not car.IsHeld then
			isStuck = car.Stuck:Look({
				Frame = car.Model:GetPivot(),
				HasGround = car.Runner:HasGround(),
				Gas = if readGas then readGas(car.Model) or 0 else 0,
			}, dt)
		else
			car.Stuck = StuckWatch.new()
		end
		if isStuck then
			car.StuckAt = os.clock()
		end
		-- Only a change is sent to the players.
		car.Model:SetAttribute(VehicleSharedService.StuckAttribute, if isStuck then true else nil)
	end
end

-- Whether a driver gives gas right beside a parked car. It is a wall for them, so
-- they stand still and still want to push it.
local function isLeaning(car: Car, place: Vector3): boolean
	if not car.Driver or (car.Block.Position - place).Magnitude > LEANING_DISTANCE then
		return false
	end
	local gas = if readGas then readGas(car.Model) else nil
	return gas == nil or gas > 0
end

local function isCarComing(car: Car): boolean
	local place = car.Block.Position
	for _, other in cars do
		if other ~= car and (ServerCar.isComing(other, place) or isLeaning(other, place)) then
			return true
		end
	end
	return false
end

-- A parked car is anchored, also with people around it. A player's own device
-- moves their body, so on the server nothing stops it, and they would walk off
-- with a loose van. Only another car can bump into a parked one and move it.
local function freezeParkedCars(dt: number)
	for _, car in cars do
		-- A robot car drives by itself.
		local isRobot = car.Model:GetAttribute("RobotLoop") ~= nil
		if car.Driver or car.IsHeld or isRobot or ServerCar.getFront(car).Driver then
			continue
		end
		if isCarComing(car) then
			if car.Block.Anchored then
				wake(car)
			end
			car.StillSeconds = 0
			car.LooseSeconds = 0
			continue
		elseif car.Block.Anchored then
			continue
		end
		local isSlow = car.Block.AssemblyLinearVelocity.Magnitude < MOST_PUSHING_SPEED
		car.LooseSeconds = if isSlow then car.LooseSeconds + dt else 0
		car.StillSeconds = if ServerCar.isStill(car) then car.StillSeconds + dt else 0
		local isPushed = car.LooseSeconds >= MOST_LOOSE_SECONDS and car.Runner:HasGround()
		-- While a guard watches, the server may still have to put the car back.
		if not car.Guard and (car.StillSeconds >= FREEZE_SECONDS or isPushed) then
			ServerCar.park(car)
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

-- Before their body goes and the seat notices it
local function onPlayerRemoving(player: Player)
	for _, car in cars do
		if ServerCar.loseDriver(car, player) then
			wake(car)
		end
	end
end

function Module:Init()
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	NetServerService:On("Unstuck", function(player: Player, uid: string)
		self:Help(player, uid)
	end)
end

function Module:Start()
	RunService.PreSimulation:Connect(holdCars)
	SchedulerSharedService:Every("VehicleGuard", GUARD_HZ, guardCars)
	SchedulerSharedService:Every("VehicleStuck", STUCK_LOOKS_HZ, lookForStuckCars)
	SchedulerSharedService:Every("VehicleParking", PARKING_CHECK_HZ, freezeParkedCars)
	SchedulerSharedService:Every("VehicleLeavers", LEAVER_CHECK_HZ, letGoOfLeavers)
end

return Module
