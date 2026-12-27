--!strict

const CollectionService = game:GetService("CollectionService")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const CrankDice = require("./CrankDice")
const EngineRevs = require("./EngineRevs")
const EngineSharedService = require("./EngineSharedService")
const FuelRules = require("./FuelRules")
const RevReport = require("./RevReport")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

const STEPS_A_SECOND = 10
-- The longest an engine is caught up after a pause of the server.
const LONGEST_STEP = 1
-- The driver's device says once a second that Start is still held. After this
-- much silence the phone or its connection has stopped, and nobody holds it.
const LONGEST_SILENCE = 3

export type Engine = {
	Model: Model,
	Seat: Seat,
	State: ColdStart.State,
	Setup: ColdStart.Setup,
	Dice: CrankDice.CrankDice,
	IsStartHeld: boolean,
	-- When the driver's device last said that Start is held.
	HeldAt: number,
	Throttle: number,
	SteppedAt: number,
	-- What the driver's device said last. Everybody else hears and sees it, and
	-- the cold start doesn't trust it.
	Report: RevReport.Report?,
	-- The battery never falls below this charge, from 0 to 100.
	LeastCharge: number,
	-- Litres of petrol in the tank
	Fuel: number,
}

--[[
	Changes an engine for one control of a CarControl message from its driver.
	It checks the value itself, since each control has its own range.
]]
export type Control = (engine: Engine, value: number, driver: Player) -> ()

local Module = setmetatable({}, EngineSharedService)

-- An engine caught.
Module.Caught = Signal.new() :: Signal.Signal<Engine>

const engines: { [string]: Engine? } = {}
const controls: { [string]: Control? } = {}
local readSpeed: ((model: Model) -> number)? = nil

local function rpmOf(engine: Engine): number
	if engine.State.Phase ~= "Running" then
		return 0
	end
	return EngineRevs.steady(
		engine.State.Choke,
		engine.Throttle,
		Module:ReadWheels(engine.Model, engine.Throttle)
	)
end

-- What everybody but the driver hears
local function heardRpmOf(engine: Engine): number
	local reported = RevReport.read(engine.Report, os.clock())
	if reported == nil or engine.State.Phase ~= "Running" then
		return rpmOf(engine)
	end
	return EngineRevs.steady(engine.State.Choke, engine.Throttle, reported)
end

local function publish(engine: Engine)
	Module:WriteState(engine.Model, engine.State, engine.Throttle, heardRpmOf(engine))
	Module:WriteSeed(engine.Model, engine.Dice.Seed)
	Module:WriteFuel(engine.Model, engine.Fuel)
end

-- Brings an engine up to this moment. Every change of its controls does so
-- first, so a crank lasts as long as the driver held Start and not as long as
-- the steps happen to be.
local function advance(engine: Engine)
	local now = os.clock()
	local dt = math.min(now - engine.SteppedAt, LONGEST_STEP)
	engine.SteppedAt = now
	local wasRunning = engine.State.Phase == "Running"
	if wasRunning then
		local speed = if readSpeed then readSpeed(engine.Model) else 0
		engine.Fuel = FuelRules.burn(engine.Fuel, speed * dt, dt)
	end
	engine.State = FuelRules.step(
		engine.Fuel,
		engine.State,
		{ IsStartHeld = engine.IsStartHeld, Throttle = engine.Throttle, Rpm = rpmOf(engine) },
		engine.Setup,
		dt,
		function(chance: number): boolean
			return engine.Dice:Roll(chance)
		end
	)
	engine.State.Charge = math.max(engine.State.Charge, engine.LeastCharge)
	if engine.State.Phase == "Running" and not wasRunning then
		Module.Caught:Fire(engine)
	end
end

local function letGo(engine: Engine)
	advance(engine)
	engine.IsStartHeld = false
	engine.Throttle = 0
	engine.Report = nil
	publish(engine)
end

local function isDriver(engine: Engine, player: Player): boolean
	local occupant = engine.Seat.Occupant
	local character = if occupant then occupant.Parent else nil
	return character ~= nil and character == player.Character
end

local function onCarControl(player: Player, uid: string, name: string, value: number)
	local engine = engines[uid]
	local control = controls[name]
	if engine == nil or control == nil or not isDriver(engine, player) then
		return
	end
	advance(engine)
	control(engine, value, player)
	publish(engine)
end

-- The step after it tells everybody.
local function onCarReport(player: Player, uid: string, rpm: number)
	local engine = engines[uid]
	if engine and isDriver(engine, player) then
		engine.Report = { Rpm = rpm, At = os.clock() }
	end
end

--[[
	Adds a control that CarControl messages can name.
]]
function Module:RegisterControl(name: string, control: Control)
	controls[name] = control
end

--[[
	Tells how fast the model of an engine moves, in m/s, because an engine burns more
	petrol on the road.
]]
function Module:SetSpeedReader(reader: (model: Model) -> number)
	readSpeed = reader
end

--[[
	Puts an engine in a model that has a Uid, with the seat its driver sits in.
	From then on the driver's CarControl messages reach it, and its state is on
	the model.
]]
function Module:Add(
	model: Model,
	seat: Seat,
	state: ColdStart.State,
	setup: ColdStart.Setup
): Engine
	local uid = Module:GetUid(model)
	local old = engines[uid]
	-- One whose model just went may still be here.
	assert(
		uid ~= "" and (old == nil or old.Model.Parent == nil),
		"An engine's model needs a Uid of its own"
	)
	local engine: Engine = {
		Model = model,
		Seat = seat,
		State = state,
		Setup = setup,
		Dice = CrankDice.new(math.random(1, 2 ^ 31 - 1)),
		IsStartHeld = false,
		HeldAt = 0,
		Throttle = 0,
		SteppedAt = os.clock(),
		Report = nil,
		LeastCharge = 0,
		Fuel = FuelRules.New,
	}
	engines[uid] = engine
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		letGo(engine)
	end)
	model.Destroying:Connect(function()
		if engines[uid] == engine then
			engines[uid] = nil
		end
	end)
	Module:WriteSeat(model, seat)
	Module:Renew(engine, state, setup)
	CollectionService:AddTag(model, Module.Tag)
	return engine
end

--[[
	Swaps the engine for a fresh one in this state, whatever the old one was
	doing.
]]
function Module:Renew(engine: Engine, state: ColdStart.State, setup: ColdStart.Setup)
	engine.State = state
	engine.Setup = setup
	engine.IsStartHeld = false
	engine.SteppedAt = os.clock()
	Module:WriteSetup(engine.Model, setup)
	publish(engine)
	Module:WriteVersion(engine.Model, Module:ReadVersion(engine.Model) + 1)
end

-- Tells an engine how cold the air around it is, in °C.
function Module:SetAir(engine: Engine, air: number)
	if engine.Setup.Air ~= air then
		advance(engine)
		engine.Setup.Air = air
		Module:WriteSetup(engine.Model, engine.Setup)
	end
end

-- Sets how many litres of petrol are in the tank of an engine.
function Module:SetFuel(engine: Engine, litres: number)
	advance(engine)
	engine.Fuel = math.clamp(litres, 0, FuelRules.Tank)
	publish(engine)
end

-- The engine in this model, or nil for a model without one.
function Module:Find(model: Model): Engine?
	local engine = engines[Module:GetUid(model)]
	return if engine and engine.Model == model then engine else nil
end

-- Every engine in the world.
function Module:GetEngines(): { Engine }
	local list: { Engine } = {}
	for _, engine in engines :: { [string]: Engine } do
		table.insert(list, engine)
	end
	return list
end

function Module:Init()
	Module:RegisterControl(Module.ChokeControl, function(engine: Engine, value: number)
		engine.State.Choke = math.clamp(value, 0, 100)
	end)
	Module:RegisterControl(Module.ThrottleControl, function(engine: Engine, value: number)
		engine.Throttle = math.clamp(value, 0, 1)
	end)
	Module:RegisterControl(Module.CrankControl, function(engine: Engine, value: number)
		local isHeld = value > 0
		if isHeld and not engine.IsStartHeld then
			engine.Dice:StartCrank()
		end
		engine.IsStartHeld = isHeld
		engine.HeldAt = os.clock()
	end)
	Module:RegisterControl(Module.IgnitionControl, function(engine: Engine, value: number)
		if value <= 0 then
			engine.State = ColdStart.switchOff(engine.State)
		end
	end)
	NetServerService:On("CarControl", onCarControl)
	NetServerService:On("CarReport", onCarReport)
	SchedulerSharedService:Every("EngineServer", STEPS_A_SECOND, function()
		for _, engine in engines :: { [string]: Engine } do
			if engine.IsStartHeld and os.clock() - engine.HeldAt > LONGEST_SILENCE then
				letGo(engine)
			else
				advance(engine)
				publish(engine)
			end
		end
	end)
end

return Module
