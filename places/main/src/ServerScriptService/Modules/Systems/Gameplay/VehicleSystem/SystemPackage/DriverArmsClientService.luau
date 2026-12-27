--!strict

const CollectionService = game:GetService("CollectionService")

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const DriverArms = require("./DriverArms")
const HandWay = require("./HandWay")
const VehicleSharedService = require("./VehicleSharedService")

--[[
	Puts the hands of everybody who drives on their steering wheel. Each device does it for
	the cars around it, and for its own player, who sees it from behind the car.
]]
local Module = {}

-- Times a second the device looks who drives.
const LOOK_HZ = 5
const FOLLOW_HZ = 60

local driversOf: { [Model]: DriverArms.DriverArms? } = {}

local function look()
	debug.profilebegin("DriversLook")
	for model, driver: DriverArms.DriverArms in driversOf :: { [Model]: DriverArms.DriverArms } do
		if not driver:IsThere() then
			driver:Destroy()
			driversOf[model] = nil
		end
	end
	for _, model in CollectionService:GetTagged(VehicleSharedService.Tag) do
		if model:IsA("Model") and driversOf[model] == nil then
			driversOf[model] = DriverArms.new(model)
		end
	end
	debug.profileend()
end

local function follow(dt: number)
	for _, driver: DriverArms.DriverArms in driversOf :: { [Model]: DriverArms.DriverArms } do
		driver:Follow(dt)
	end
end

--[[
	Takes the right hand of whoever drives this car to something beside the steering wheel,
	or back to the wheel with nil.
]]
function Module:Reach(model: Model, thing: HandWay.Thing?)
	local driver = driversOf[model]
	if driver then
		driver:Reach(thing)
	end
end

function Module:Start()
	SchedulerSharedService:Every("DriversLook", LOOK_HZ, look)
	SchedulerSharedService:Every("DriversHands", FOLLOW_HZ, follow)
end

return Module
