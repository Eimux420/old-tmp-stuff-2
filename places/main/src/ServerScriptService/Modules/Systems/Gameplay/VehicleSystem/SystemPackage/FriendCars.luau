--!strict

const CollectionService = game:GetService("CollectionService")

const ChassisRunner = require("./ChassisRunner")
const VehicleSharedService = require("./VehicleSharedService")
const VehicleTypes = require("./VehicleTypes")
const WheelRig = require("./WheelRig")

-- Studs from the camera from which on nobody sees a wheel turn
const SEEN = 300
-- How quickly the front wheels follow the news of how they are turned. After
-- 1 / STEER_SPEED seconds a third of the way is left.
const STEER_SPEED = 10
-- A car that stood this many seconds needs no more looks at its wheels.
const SETTLE_SECONDS = 1
const STILL_STUDS = 0.002
const STILL_STEER = 0.002

type FriendCar = {
	Model: Model,
	Block: BasePart,
	Vehicle: VehicleTypes.Vehicle,
	-- Only for what its wheels stand on. It puts no force on the car.
	Runner: ChassisRunner.ChassisRunner,
	Rig: WheelRig.WheelRig,
	-- Where it was in the last frame, or nil while nobody looked
	Last: CFrame?,
	Steer: number,
	StillSeconds: number,
}

--[[
	Turns and steers the wheels of the cars that this device doesn't drive. Each
	device does it by itself: a Motor6D's Transform stays on the device that sets it.
]]
local Module = {}

const cars: { [Model]: FriendCar? } = {}

local function add(model: Instance)
	if not model:IsA("Model") or cars[model] then
		return
	end
	local vehicle, block = VehicleSharedService:GetVehicle(model), model.PrimaryPart
	if vehicle and block then
		cars[model] = {
			Model = model,
			Block = block,
			Vehicle = vehicle,
			Runner = ChassisRunner.new(model, vehicle),
			Rig = WheelRig.new(model),
			Last = nil,
			Steer = 0,
			StillSeconds = 0,
		}
	end
end

local function readSteer(car: FriendCar): number
	local steer = car.Model:GetAttribute(VehicleSharedService.SteerAttribute)
	return if typeof(steer) == "number" then steer else 0
end

local function stepCar(car: FriendCar, dt: number)
	local frame = car.Block.CFrame
	local last = car.Last or frame
	car.Last = frame
	local steer = car.Steer + (readSteer(car) - car.Steer) * (1 - math.exp(-STEER_SPEED * dt))
	local isStill = (frame.Position - last.Position).Magnitude < STILL_STUDS
		and math.abs(steer - car.Steer) < STILL_STEER
	car.Steer = steer
	car.StillSeconds = if isStill then car.StillSeconds + dt else 0
	if car.StillSeconds > SETTLE_SECONDS then
		return
	end
	car.Runner:Look()
	local definition = car.Vehicle.Definition
	car.Rig:Roll(definition, car.Runner.Contacts, last, frame, steer * definition.SteerAngle)
end

--[[
	Moves the wheels that can be seen from eyes, for a frame of dt seconds. The car
	that this player drives does it by itself.
]]
function Module.step(eyes: Vector3, driven: Model?, dt: number)
	debug.profilebegin("FriendCars")
	for model, car: FriendCar in cars :: { [Model]: FriendCar } do
		if model == driven or (car.Block.Position - eyes).Magnitude > SEEN then
			car.Last = nil
			car.StillSeconds = 0
		else
			stepCar(car, dt)
		end
	end
	debug.profileend()
end

function Module.start()
	CollectionService:GetInstanceAddedSignal(VehicleSharedService.Tag):Connect(add)
	CollectionService:GetInstanceRemovedSignal(VehicleSharedService.Tag)
		:Connect(function(model: Instance)
			cars[model :: Model] = nil
		end)
	for _, model in CollectionService:GetTagged(VehicleSharedService.Tag) do
		add(model)
	end
end

return Module
