--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const ChassisRunner = require("./ChassisRunner")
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
-- Studs that a player can have moved since their device triggered a prompt
const PROMPT_SLACK = 6

type Car = {
	Model: Model,
	Block: BasePart,
	DriverSeat: Seat,
	Driver: Player?,
	-- Holds the car up while nobody drives it
	Runner: ChassisRunner.ChassisRunner,
	StillSeconds: number,
}

type Rider = {
	-- What was made massless for the seat, to undo it
	Parts: { BasePart },
	-- Sees what the player takes in hand while they sit
	Added: RBXScriptConnection,
}

local Module = setmetatable({}, VehicleSharedService)

const cars: { Car } = {}
const riders: { [Humanoid]: Rider? } = {}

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

-- A seated player weighs nothing, because the driving physics goes by the
-- car's own numbers. A body that Roblox weighs would tip the car to its side.
local function setLight(humanoid: Humanoid)
	local character = humanoid.Parent
	if not character then
		return
	end
	local parts = {}
	local function lighten(item: Instance)
		if item:IsA("BasePart") and not item.Massless then
			item.Massless = true
			table.insert(parts, item)
		end
	end
	for _, item in character:GetDescendants() do
		lighten(item)
	end
	riders[humanoid] = {
		Parts = parts,
		Added = character.DescendantAdded:Connect(lighten),
	}
end

local function setHeavy(humanoid: Humanoid)
	local rider = riders[humanoid]
	if rider then
		rider.Added:Disconnect()
		for _, part in rider.Parts do
			part.Massless = false
		end
	end
	riders[humanoid] = nil
end

-- Lets the car move, for its driver only. Roblox forgets who owns a part when
-- it is anchored, and gives it to the nearest player once it isn't.
local function wake(car: Car)
	if not car.Block:IsDescendantOf(workspace) then
		return
	end
	car.StillSeconds = 0
	car.Block.Anchored = false
	car.Block:SetNetworkOwner(car.Driver)
end

local function watchSeat(car: Car, seat: Seat)
	local prompt = seat:FindFirstChildOfClass("ProximityPrompt")
	local seated: Humanoid? = nil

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
		local left = seated
		local occupant = seat.Occupant
		if occupant == left then
			return
		end
		seated = occupant
		if prompt then
			prompt.Enabled = occupant == nil
		end
		if left then
			setHeavy(left)
		end
		if occupant then
			setLight(occupant)
		end

		if seat == car.DriverSeat then
			car.Driver = if occupant and occupant.Parent
				then Players:GetPlayerFromCharacter(occupant.Parent)
				else nil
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
		Driver = nil,
		Runner = ChassisRunner.new(model, vehicle),
		StillSeconds = 0,
	}
	table.insert(cars, car)
	for _, seat in model:GetChildren() do
		if seat:IsA("Seat") then
			watchSeat(car, seat)
		end
	end
	block:SetNetworkOwner(nil)

	-- A car that falls off the world loses its parts and leaves an empty model.
	block.AncestryChanged:Connect(function()
		local index = table.find(cars, car)
		if index and not block:IsDescendantOf(workspace) then
			table.remove(cars, index)
			model:Destroy()
		end
	end)
end

local function holdParkedCars(dt: number)
	for _, car in cars do
		if not car.Driver and not car.Block.Anchored then
			car.Runner:Hold(dt)
		end
	end
end

local function freezeParkedCars(dt: number)
	for _, car in cars do
		if car.Driver then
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

function Module:Start()
	RunService.PreSimulation:Connect(holdParkedCars)
	SchedulerSharedService:Every("VehicleParking", PARKING_CHECK_HZ, freezeParkedCars)
end

return Module
