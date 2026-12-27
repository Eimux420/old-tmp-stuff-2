--!strict

const CabinRules = require("../SystemPackage/CabinRules")
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SurvivalServerService = require("../SystemPackage/SurvivalServerService")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

--[[
	How warm it is in the cars: a shelter for whoever sits in one.
]]
local Module = {}

-- Where a warm heater brings the cabin, in °C, by the name of the car. Sitting
-- in any other car is like standing outdoors.
const WARM_VALUES: { [string]: number? } = { Valko = 20 }

-- °C in each cabin
local cabins: { [Instance]: number } = {}

local function engineOf(car: Model): CabinRules.Engine
	local temperature = car:GetAttribute("Temperature")
	return {
		IsRunning = car:GetAttribute("Running") == true,
		Temperature = if typeof(temperature) == "number" then temperature else -math.huge,
		IsHeaterHigh = car:GetAttribute("Heater") == 1,
	}
end

local function update(dt: number)
	local outside = ClockSharedService:GetAir()
	local before = cabins
	-- A new list each time, so cars that are gone drop out.
	cabins = {}
	for _, car in VehicleServerService:GetCars() do
		local warmValue = WARM_VALUES[car.Name]
		if warmValue then
			local air = before[car] or outside
			cabins[car] = CabinRules.step(air, outside, engineOf(car), warmValue, dt)
		end
	end
end

local function airAround(player: Player): number?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	-- Roblox sometimes leaves SeatPart set after somebody got up.
	local seat = if humanoid and humanoid.Sit then humanoid.SeatPart else nil
	local car = seat and seat:FindFirstAncestorOfClass("Model")
	return if car then cabins[car] else nil
end

function Module:Init()
	SurvivalServerService:AddShelter(airAround)
	SchedulerSharedService:Every("Cabins", 1, update)
end

return Module
