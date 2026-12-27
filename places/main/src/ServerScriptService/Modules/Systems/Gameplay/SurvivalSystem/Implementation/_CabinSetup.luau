--!strict

const CabinRules = require("../SystemPackage/CabinRules")
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SurvivalServerService = require("../SystemPackage/SurvivalServerService")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const WarmthTest = require("./WarmthTest")
const WindscreenRules = require("../SystemPackage/WindscreenRules")

--[[
	How warm it is in the cars: a shelter for whoever sits in one. The same cold
	freezes their windscreens over.
]]
local Module = {}

-- Where a warm heater brings the cabin, in °C, by the name of the car. Sitting
-- in any other car is like standing outdoors.
const WARM_VALUES: { [string]: number? } = { Valko = 20 }

-- °C in each cabin
local cabins: { [Instance]: number } = {}
-- In-game hours that each windscreen has stood in the frost. A car is not here until
-- its engine has run, so a new one is clear on its first drive, whenever that is.
local windscreens: { [Instance]: number } = {}
-- What the clock said at the last look
local lastMoment: number? = nil

local function engineOf(car: Model): CabinRules.Engine
	local temperature = car:GetAttribute("Temperature")
	return {
		IsRunning = car:GetAttribute("Running") == true,
		Temperature = if typeof(temperature) == "number" then temperature else -math.huge,
		IsHeaterHigh = car:GetAttribute("Heater") == 1,
	}
end

local function isEmpty(car: Model): boolean
	for _, seat in car:GetChildren() do
		if seat:IsA("Seat") and seat.Occupant then
			return false
		end
	end
	return true
end

local function update(dt: number)
	local outside = ClockSharedService:GetAir()
	local moment = ClockSharedService:GetMoment()
	local passed = { Hours = moment - (lastMoment or moment), Seconds = dt }
	lastMoment = moment
	local oldCabins, oldWindscreens = cabins, windscreens
	-- New lists each time, so cars that are gone drop out.
	cabins, windscreens = {}, {}
	for _, car in VehicleServerService:GetCars() do
		local warmValue = WARM_VALUES[car.Name]
		if warmValue then
			local engine = engineOf(car)
			local air = oldCabins[car] or outside
			cabins[car] = CabinRules.step(air, outside, engine, warmValue, dt)
			local hours = oldWindscreens[car] or if engine.IsRunning then 0 else nil
			if hours then
				hours = WindscreenRules.step(hours, outside, engine, isEmpty(car), passed)
				windscreens[car] = hours
				car:SetAttribute(WindscreenRules.Attribute, WindscreenRules.cover(hours))
			end
		end
	end
end

-- For the test panel: nobody waits for the frost in a try.
local function setWindscreens(_player: Player, args: string?)
	for _, state in WarmthTest.Windscreens do
		if state.Name == args then
			for _, car in VehicleServerService:GetCars() do
				windscreens[car] = state.Hours
			end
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
	DevToolsServerService:On(WarmthTest.WindscreenCommand, setWindscreens)
end

return Module
