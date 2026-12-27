--!strict

const Players = game:GetService("Players")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

const ColdStartTest = require("./ColdStartTest")
const EngineDrawer = require("./EngineDrawer")
const EngineServerService = require("../SystemPackage/EngineServerService")
const Headlights = require("./Headlights")
const Heater = require("./Heater")
const PetrolCap = require("@self/PetrolCap")
const RearLamps = require("./RearLamps")
const SteerControl = require("./SteerControl")
const Tank = require("@self/Tank")
const TestControls = require("@self/TestControls")
const Units =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/Units")
const readAir = require("@self/readAir")

type Engine = EngineServerService.Engine

-- The vehicles whose engine has to be started. Every other one just drives.
const COLD: { [string]: boolean } = { Valko = true }

--[[
	Puts a cold engine into every van that comes into the world, with the petrol
	that its farm remembers, and gives new players an easy first start.
]]
local Module = {}

-- How often the server looks whether a driver is new to starting engines
const LOOKS_A_SECOND = 2

local count = 0
const engines: { [Model]: Engine } = {}

local function getDriver(engine: Engine): Player?
	local occupant = engine.Seat.Occupant
	return if occupant then Players:GetPlayerFromCharacter(occupant.Parent) else nil
end

local function getDrawer(player: Player): EngineDrawer.Starts?
	return SaveServerService:PlayerDrawer(player, EngineDrawer)
end

-- The first start of a new player's life works within three tries (file 01,
-- section 7.4).
local function isNewDriver(engine: Engine): boolean
	local driver = getDriver(engine)
	local starts = if driver then getDrawer(driver) else nil
	return starts ~= nil and not starts.hasStarted
end

-- A new player can sit down before their save is open, or in a van that a friend
-- left running and that they stop. So the server looks again and again.
local function helpNewDrivers()
	for _, engine in engines do
		local state = engine.State
		local isResting = state.Phase == "Off" or state.Phase == "Stalled"
		local canStart = isResting and engine.Fuel > 0
		if canStart and state.FirstTry == 0 and isNewDriver(engine) then
			state.FirstTry = 1
		end
	end
end

local function feelAir()
	local air = readAir()
	for model, engine in engines do
		if model:GetAttribute(ColdStartTest.TestAirAttribute) == nil then
			EngineServerService:SetAir(engine, air)
		end
	end
end

local function onDriverChanged(engine: Engine)
	local driver = getDriver(engine)
	if driver and not DevToolsServerService:IsDeveloper(driver) then
		TestControls.undo(engine)
	end
	local isTried = engine.Model:GetAttribute(ColdStartTest.FirstStartAttribute) == true
	local isStarted = engine.State.Phase == "Running"
	if not (isTried or isStarted) and driver and not isNewDriver(engine) then
		engine.State.FirstTry = 0
	end
	helpNewDrivers()
	if not driver then
		-- Nobody is there any more to say that the brake is let go.
		RearLamps.set(engine.Model, 0)
	end
end

local function onCaught(engine: Engine)
	engine.Model:SetAttribute(ColdStartTest.FirstStartAttribute, nil)
	local driver = getDriver(engine)
	local starts = if driver then getDrawer(driver) else nil
	if starts then
		starts.hasStarted = true
	end
end

local function saveTank(engine: Engine)
	Tank.write(EngineServerService:GetUid(engine.Model), engine.Fuel)
end

local function saveTanks()
	for _, engine in engines do
		saveTank(engine)
	end
end

local function getSpeed(model: Model): number
	local block = model.PrimaryPart
	return if block then block.AssemblyLinearVelocity.Magnitude * Units.MetresPerStud else 0
end

local function onCarAdded(model: Model)
	if not COLD[model:GetAttribute(VehicleServerService.NameAttribute) :: string] then
		return
	end
	local seat = model:FindFirstChild(VehicleServerService.DriverSeat)
	assert(seat and seat:IsA("Seat"), "A van needs a driver's seat")
	-- One that belongs to a farm brings its own.
	if EngineServerService:GetUid(model) == "" then
		count += 1
		model:SetAttribute("Uid", `van{count}`)
	end
	local setup = table.clone(ColdStartTest.StartSetup)
	setup.Air = readAir()
	local engine = EngineServerService:Add(
		model,
		seat,
		ColdStart.new(setup.Air, ColdStartTest.StartCharge),
		setup
	)
	engine.LeastCharge = ColdStartTest.LeastCharge
	EngineServerService:SetFuel(engine, Tank.read(EngineServerService:GetUid(model)))
	engines[model] = engine
	PetrolCap.open(engine)
	model.Destroying:Once(function()
		-- One that fell off the world comes back, with the same petrol.
		saveTank(engine)
		engines[model] = nil
	end)
	Headlights.set(model, false)
	Heater.set(model, false)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		onDriverChanged(engine)
	end)
end

function Module:Init()
	SaveServerService:AddDrawer(EngineDrawer)
	TestControls.register()
	EngineServerService:RegisterControl(Headlights.Control, function(engine: Engine, value: number)
		Headlights.set(engine.Model, value > 0)
	end)
	EngineServerService:RegisterControl(Heater.Control, function(engine: Engine, value: number)
		Heater.set(engine.Model, value > 0)
	end)
	EngineServerService:RegisterControl(RearLamps.Control, function(engine: Engine, value: number)
		RearLamps.set(engine.Model, value)
	end)
	EngineServerService:RegisterControl(
		SteerControl.Control,
		function(engine: Engine, value: number)
			VehicleServerService:SetSteer(engine.Model, value)
		end
	)
	EngineServerService:SetWheelReader(function(model: Model, throttle: number): number?
		return VehicleServerService:GetEngineRpm(model, throttle)
	end)
	EngineServerService:SetSpeedReader(getSpeed)
	VehicleServerService:SetGasReader(function(model: Model): number?
		local engine = engines[model]
		return if engine and engine.State.Phase == "Running" then engine.Throttle else nil
	end)
	EngineServerService.Caught:Connect(onCaught)
	VehicleServerService.CarAdded:Connect(onCarAdded)
	SaveServerService.FarmSaving:Connect(saveTanks)
end

function Module:Start()
	SchedulerSharedService:Every("EngineNewDrivers", LOOKS_A_SECOND, helpNewDrivers)
	SchedulerSharedService:Every("EngineAir", LOOKS_A_SECOND, feelAir)
end

return Module
