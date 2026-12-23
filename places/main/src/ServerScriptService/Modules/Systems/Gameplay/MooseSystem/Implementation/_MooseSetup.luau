--!strict

const Players = game:GetService("Players")

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MooseCatalog = require("../SystemPackage/MooseCatalog")
const MooseRules = require("../SystemPackage/MooseRules")
const MooseSharedService = require("../SystemPackage/MooseSharedService")
const MooseTest = require("./MooseTest")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const StoryServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StoryServerService"
)
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)
const isFirstDrive = require("./isFirstDrive")

const LOOKS_A_SECOND = 10
-- The one place where it crosses so far. The village lies before it on its road.
const CROSSING = MapCatalog.MooseCrossings[1]
-- A car on its way to the village brings the moose from this far off, and not when
-- it is so near already that the moose would pop up.
const FAR, NEAR = 800, 260
-- Studs a second of a car that drives
const DRIVES = 5
-- Studs from a car's middle to its nose
const NOSE = 8
-- What counts as a touch, and how far before the moose must be free
const TOUCH = 0.8
const AHEAD = 5
-- Around the moose, so that it doesn't push a car when it turns
const TURN_ROOM = 10
const TALL = 16
-- Where the test panel puts the van, before the crossing and off the middle
const TEST_BEFORE, TEST_OFF = 700, 7

--[[
	Sends one slow moose across the road when a farm drives to the shop for the
	first time. Every farm meets it once on a server.
]]
local Module = {}

-- The farms that had their moose, and those that a developer sends out
local hasMet: { [string]: boolean? } = {}
local isTested: { [string]: boolean? } = {}

local crossing: MooseRules.Crossing? = nil
local road = CFrame.identity

local function findGround(place: Vector2): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	local hit =
		workspace:Raycast(Vector3.new(place.X, 200, place.Y), Vector3.new(0, -400, 0), params)
	return if hit then hit.Position else nil
end

-- How many studs a car still has to the crossing, or less than 0 behind it, and
-- how fast it comes nearer. It counts toward the village.
local function getWay(car: Model): (number?, number)
	local block = car.PrimaryPart
	if block == nil then
		return nil, 0
	end
	local place = Vector2.new(block.Position.X, block.Position.Z)
	local spot = Roads.find(place)
	if spot == nil or spot.Road ~= CROSSING.Road then
		return nil, 0
	end
	local velocity = block.AssemblyLinearVelocity
	return spot.Along - CROSSING.Along, -Vector2.new(velocity.X, velocity.Z):Dot(spot.Way)
end

local function getDriver(car: Model): Player?
	local seat = car:FindFirstChild(VehicleSharedService.DriverSeat)
	local occupant = if seat and seat:IsA("Seat") then seat.Occupant else nil
	return if occupant then Players:GetPlayerFromCharacter(occupant.Parent) else nil
end

local function isDue(farmId: string): boolean
	if isTested[farmId] then
		return true
	end
	local story = StoryServerService:GetStory(farmId)
	return not hasMet[farmId] and story ~= nil and isFirstDrive(story)
end

local function begin(farmId: string)
	local spot = Roads.at(CROSSING.Road, CROSSING.Along)
	local ground = findGround(spot.Place)
	if ground then
		hasMet[farmId] = true
		isTested[farmId] = nil
		-- It comes from the left of whoever drives to the village, so it is still in
		-- their lane when they get there.
		road = CFrame.lookAlong(ground, Vector3.new(spot.Way.Y, 0, -spot.Way.X))
		crossing = MooseRules.new()
	end
end

local function lookForCars()
	for _, car in VehicleServerService:GetCars() do
		local studs, speed = getWay(car)
		if studs and studs < FAR and studs > NEAR and speed > DRIVES then
			local driver = getDriver(car)
			local farm = if driver then FarmServerService:GetFarmOf(driver) else nil
			if farm and isDue(farm.Id) then
				begin(farm.Id)
				return
			end
		end
	end
end

local function getArrival(): number
	local first = math.huge
	for _, car in VehicleServerService:GetCars() do
		local studs, speed = getWay(car)
		-- Also a car that comes from the village
		if studs and studs * speed > 0 then
			first = math.min(first, math.max(math.abs(studs) - NOSE, 0) / math.abs(speed))
		end
	end
	return first
end

local function isAnyIn(place: CFrame, size: Vector3, models: { Instance }): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = models
	params.RespectCanCollide = true
	return #workspace:GetPartBoundsInBox(place, size, params) > 0
end

local function look(place: CFrame): MooseRules.Sight
	local cars: { Instance } = VehicleServerService:GetCars() :: any
	local everybody = table.clone(cars)
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(everybody, player.Character)
		end
	end
	local wall, middle = MooseCatalog.WallSize, place * CFrame.new(MooseCatalog.WallMiddle)
	local front = middle * CFrame.new(0, 0, -(wall.Z + AHEAD) / 2 - TOUCH)
	return {
		Arrival = getArrival(),
		IsTouched = isAnyIn(
			middle,
			Vector3.new(wall.X + 2 * TOUCH, TALL, wall.Z + 2 * TOUCH),
			cars
		),
		IsBlocked = isAnyIn(front, Vector3.new(wall.X, TALL, AHEAD), everybody),
		CanTurn = not isAnyIn(middle, Vector3.new(TURN_ROOM, TALL, TURN_ROOM), cars),
	}
end

local function write(now: MooseRules.Crossing)
	local time = workspace:GetServerTimeNow()
	MooseSharedService:Write({
		Road = road,
		Off = now.Off,
		At = time,
		Facing = now.Facing,
		IsWalking = now.IsWalking,
		ShakeUntil = time + now.ShakeSeconds,
	})
end

local function step(dt: number)
	local now = crossing
	if now == nil then
		lookForCars()
		if crossing then
			write(crossing)
		end
		return
	end
	local wasWalking, facing, shaking = now.IsWalking, now.Facing, now.ShakeSeconds
	local isGone =
		MooseRules.step(now, look(MooseSharedService:GetPlace(road, now.Off, now.Facing)), dt)
	if isGone then
		crossing = nil
		MooseSharedService:Write(nil)
	elseif now.IsWalking ~= wasWalking or now.Facing ~= facing or now.ShakeSeconds > shaking then
		write(now)
	end
end

-- Seats a developer in their van, at home or on the road before the crossing.
local function sendOutAsync(player: Player, isNear: boolean)
	local farm = FarmServerService:GetFarmOf(player)
	local van = if farm then VehicleServerService:Find(farm.VanId) else nil
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if farm == nil or van == nil or humanoid == nil then
		return
	end
	-- Nobody can move a van that somebody sits in.
	bringPlayerAsync(player, van:GetPivot() * CFrame.new(-8, 4, 0))
	task.wait(0.2)
	crossing = nil
	MooseSharedService:Write(nil)
	isTested[farm.Id] = true
	if isNear then
		local spot = Roads.at(CROSSING.Road, CROSSING.Along + TEST_BEFORE)
		local right = Vector2.new(spot.Way.Y, -spot.Way.X)
		local ground = findGround(spot.Place + TEST_OFF * right)
		if ground then
			local way = -Vector3.new(spot.Way.X, 0, spot.Way.Y)
			VehicleServerService:Move(farm.VanId, CFrame.lookAlong(ground + Vector3.yAxis, way))
		end
	else
		FarmServerService:BringVanHome(farm.Id)
	end
	bringPlayerAsync(player, van:GetPivot() * CFrame.new(-8, 4, 0))
	local seat = van:FindFirstChild(VehicleSharedService.DriverSeat)
	if seat and seat:IsA("Seat") and seat.Occupant == nil then
		VehicleServerService:LetIn(seat, humanoid)
		seat:Sit(humanoid)
	end
end

function Module:Init()
	if not MooseCatalog.IsOn then
		return
	end
	FarmServerService.Gone:Connect(function(farmId: string)
		hasMet[farmId] = nil
		isTested[farmId] = nil
	end)
	for command, isNear in { [MooseTest.FirstDrive] = false, [MooseTest.Near] = true } do
		DevToolsServerService:On(command, function(player: Player)
			task.spawn(sendOutAsync, player, isNear)
		end)
	end
end

function Module:Start()
	if MooseCatalog.IsOn then
		SchedulerSharedService:Every("Moose", LOOKS_A_SECOND, step)
	end
end

return Module
