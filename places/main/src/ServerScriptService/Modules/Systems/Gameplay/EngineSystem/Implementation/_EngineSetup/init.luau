--!strict

const Players = game:GetService("Players")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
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
const TestControls = require("@self/TestControls")

type Engine = EngineServerService.Engine

-- The vehicles whose engine has to be started. Every other one just drives.
const COLD: { [string]: boolean } = { Valko = true }

--[[
	Puts a cold engine into every van that comes into the world, and gives new
	players an easy first start.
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
		if isResting and state.FirstTry == 0 and isNewDriver(engine) then
			state.FirstTry = 1
		end
	end
end

local function onDriverChanged(engine: Engine)
	local isTried = engine.Model:GetAttribute(ColdStartTest.FirstStartAttribute) == true
	local isStarted = engine.State.Phase == "Running"
	if not (isTried or isStarted) and getDriver(engine) and not isNewDriver(engine) then
		engine.State.FirstTry = 0
	end
	helpNewDrivers()
end

local function onCaught(engine: Engine)
	engine.Model:SetAttribute(ColdStartTest.FirstStartAttribute, nil)
	local driver = getDriver(engine)
	local starts = if driver then getDrawer(driver) else nil
	if starts then
		starts.hasStarted = true
	end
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
	local engine = EngineServerService:Add(
		model,
		seat,
		ColdStart.new(ColdStartTest.StartAir, ColdStartTest.StartCharge),
		table.clone(ColdStartTest.StartSetup)
	)
	engine.LeastCharge = ColdStartTest.LeastCharge
	engines[model] = engine
	model.Destroying:Once(function()
		engines[model] = nil
	end)
	Headlights.set(model, false)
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
	EngineServerService:SetWheelReader(function(model: Model, throttle: number): number?
		return VehicleServerService:GetEngineRpm(model, throttle)
	end)
	EngineServerService.Caught:Connect(onCaught)
	VehicleServerService.CarAdded:Connect(onCarAdded)
end

function Module:Start()
	SchedulerSharedService:Every("EngineNewDrivers", LOOKS_A_SECOND, helpNewDrivers)
end

return Module
