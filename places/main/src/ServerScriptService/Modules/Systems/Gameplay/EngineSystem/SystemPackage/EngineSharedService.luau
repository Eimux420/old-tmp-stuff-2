--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

const FuelRules = require("./FuelRules")

--[[
	How the state of an engine reaches the clients: as attributes of the model
	it is in. Only the server writes them, and every client reads them, so a
	player who joins late hears the same engine.

	The model carries the tag Tag and the attributes Uid and Seat, the name of
	the seat its driver sits in.
]]
local Module = {}
Module.__index = Module

Module.Tag = "Engine"

-- The controls of a CarControl message. Choke runs from 0 to 100 and throttle
-- from 0 to 1. Crank is 1 while Start is held, and ignition 0 turns the engine
-- off.
Module.ChokeControl = "choke"
Module.CrankControl = "crank"
Module.ThrottleControl = "throttle"
Module.IgnitionControl = "ignition"

-- The steps the numbers are rounded to, so an attribute only travels when
-- something worth showing has changed.
const TEMPERATURE_STEP = 0.2
const CHARGE_STEP = 0.5
const THROTTLE_STEP = 0.05
const RPM_STEP = 50
const LEAN_STEP = 0.5
const FUEL_STEP = 0.1
-- Nothing shows the exact time an engine has run, only its first minute's
-- steam, stalls and smoke.
const RUN_STEP = 5
-- The revs shoot up at the catch and settle within the first seconds.
const FIRST_RUN_STEP = 0.25
const LONGEST_RUN = 90

const DEFAULT_SETUP: ColdStart.Setup = {
	Air = 0,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 0,
}

local readWheels: ((model: Model, throttle: number) -> number?)? = nil

local function round(value: number, step: number): number
	return math.round(value / step) * step
end

local function roundRunTime(seconds: number): number
	local step = if seconds < RUN_STEP then FIRST_RUN_STEP else RUN_STEP
	return math.min(round(seconds, step), LONGEST_RUN)
end

local function readNumber(model: Model, name: string, default: number): number
	local value = model:GetAttribute(name)
	return if type(value) == "number" then value else default
end

local function readFlag(model: Model, name: string, default: boolean): boolean
	local value = model:GetAttribute(name)
	return if type(value) == "boolean" then value else default
end

function Module:GetUid(model: Model): string
	local uid = model:GetAttribute("Uid")
	return if type(uid) == "string" then uid else ""
end

--[[
	Tells how fast the wheels turn the running engine of a model, in rpm. The
	reader answers nil for an engine that has no wheels.
]]
function Module:SetWheelReader(reader: (model: Model, throttle: number) -> number?)
	readWheels = reader
end

function Module:ReadWheels(model: Model, throttle: number): number?
	return if readWheels then readWheels(model, throttle) else nil
end

function Module:WriteSeat(model: Model, seat: Seat)
	model:SetAttribute("Seat", seat.Name)
end

--[[
	The driver's seat. With streaming it can arrive after its model.
]]
function Module:FindSeat(model: Model): Seat?
	local name = model:GetAttribute("Seat")
	local seat = if type(name) == "string" then model:FindFirstChild(name, true) else nil
	return if seat and seat:IsA("Seat") then seat else nil
end

--[[
	The seed of the next crank, which the driver's device rolls from as well.
]]
function Module:ReadSeed(model: Model): number
	return readNumber(model, "Seed", 1)
end

--[[
	Goes up by 1 each time the server puts a fresh engine in the model.
]]
function Module:ReadVersion(model: Model): number
	return readNumber(model, "Version", 0)
end

function Module:ReadThrottle(model: Model): number
	return readNumber(model, "Throttle", 0)
end

function Module:ReadRpm(model: Model): number
	return readNumber(model, "Rpm", 0)
end

--[[
	Litres of petrol in the tank. It is 0 only when there is not a drop left.
]]
function Module:ReadFuel(model: Model): number
	return readNumber(model, "Fuel", FuelRules.New)
end

function Module:ReadState(model: Model): ColdStart.State
	local state = ColdStart.new(
		readNumber(model, "Temperature", 0),
		readNumber(model, "Charge", 0),
		{ Choke = readNumber(model, "Choke", 0) }
	)
	local phase = model:GetAttribute("Phase")
	if phase == "Clicking" or phase == "Cranking" or phase == "Running" or phase == "Stalled" then
		state.Phase = phase
	end
	state.Wetness = readNumber(model, "Wetness", 0)
	state.IsFlooded = readFlag(model, "Flooded", false)
	state.FirstTry = readNumber(model, "FirstTry", 0)
	state.Coughs = readNumber(model, "Coughs", 0)
	state.RunTime = readNumber(model, "RunTime", 0)
	state.LeanTime = readNumber(model, "LeanTime", 0)
	state.RichTime = readNumber(model, "RichTime", 0)
	return state
end

function Module:ReadSetup(model: Model): ColdStart.Setup
	return {
		Air = readNumber(model, "Air", DEFAULT_SETUP.Air),
		Oil = if model:GetAttribute("Oil") == "Summer" then "Summer" else "Winter",
		Weather = readNumber(model, "Weather", DEFAULT_SETUP.Weather),
		HasChokeHelper = readFlag(model, "ChokeHelper", DEFAULT_SETUP.HasChokeHelper),
		SoonestCatch = readNumber(model, "SoonestCatch", DEFAULT_SETUP.SoonestCatch),
	}
end

function Module:WriteState(model: Model, state: ColdStart.State, throttle: number, rpm: number)
	model:SetAttribute("Phase", state.Phase)
	model:SetAttribute("Running", state.Phase == "Running")
	model:SetAttribute("Rpm", round(rpm, RPM_STEP))
	model:SetAttribute("Throttle", round(throttle, THROTTLE_STEP))
	model:SetAttribute("Choke", round(state.Choke, 1))
	model:SetAttribute("Temperature", round(state.Temperature, TEMPERATURE_STEP))
	model:SetAttribute("Charge", round(state.Charge, CHARGE_STEP))
	model:SetAttribute("Wetness", round(state.Wetness, 1))
	model:SetAttribute("Flooded", state.IsFlooded)
	model:SetAttribute("FirstTry", state.FirstTry)
	model:SetAttribute("Coughs", state.Coughs)
	model:SetAttribute("RunTime", roundRunTime(state.RunTime))
	model:SetAttribute("LeanTime", round(state.LeanTime, LEAN_STEP))
	model:SetAttribute("RichTime", math.min(round(state.RichTime, RUN_STEP), LONGEST_RUN))
end

function Module:WriteFuel(model: Model, fuel: number)
	model:SetAttribute("Fuel", if fuel > 0 then math.max(round(fuel, FUEL_STEP), FUEL_STEP) else 0)
end

function Module:WriteSeed(model: Model, seed: number)
	model:SetAttribute("Seed", seed)
end

function Module:WriteVersion(model: Model, version: number)
	model:SetAttribute("Version", version)
end

function Module:WriteSetup(model: Model, setup: ColdStart.Setup)
	model:SetAttribute("Air", setup.Air)
	model:SetAttribute("Oil", setup.Oil)
	model:SetAttribute("Weather", setup.Weather)
	model:SetAttribute("ChokeHelper", setup.HasChokeHelper)
	model:SetAttribute("SoonestCatch", setup.SoonestCatch)
end

return Module
