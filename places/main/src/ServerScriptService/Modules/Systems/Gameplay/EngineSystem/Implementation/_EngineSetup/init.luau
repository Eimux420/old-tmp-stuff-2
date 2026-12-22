--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

const ColdStartTest = require("./ColdStartTest")
const EngineServerService = require("../SystemPackage/EngineServerService")
const TestVan = require("@self/TestVan")

type Engine = EngineServerService.Engine

-- The middle of the test area, on the ground straight ahead of the spawn.
const AREA = CFrame.new(0, 0, -60)
const VAN_UID = "testvan"

--[[
	Builds the cold start test: half a van with its engine out in front, and the
	panel's controls that make the morning colder or the battery weaker.
]]
local Module = {}

-- What the panel has set last. A fresh engine starts from it.
local charge = ColdStartTest.StartCharge
local isFirstColdStart = false

-- A change of the morning always brings back a cold engine, so every start is
-- a fair one to compare.
local function makeCold(engine: Engine, change: ((setup: ColdStart.Setup) -> ())?)
	local setup = table.clone(engine.Setup)
	if change then
		change(setup)
	end
	local state = ColdStart.new(setup.Air, charge, {
		Choke = engine.State.Choke,
		IsFirstColdStart = isFirstColdStart,
	})
	EngineServerService:Renew(engine, state, setup)
end

local function registerControl(name: string, control: (engine: Engine, value: number) -> ())
	EngineServerService:RegisterControl(
		name,
		function(engine: Engine, value: number, driver: Player)
			if ColdStartTest.isTester(driver) then
				control(engine, value)
			end
		end
	)
end

local function registerPanel()
	registerControl(ColdStartTest.AirControl, function(engine: Engine, value: number)
		makeCold(engine, function(setup)
			setup.Air = math.clamp(value, ColdStartTest.ColdestAir, ColdStartTest.WarmestAir)
		end)
	end)
	registerControl(ColdStartTest.ChargeControl, function(engine: Engine, value: number)
		charge = math.clamp(value, 0, 100)
		makeCold(engine)
	end)
	registerControl(ColdStartTest.SummerOilControl, function(engine: Engine, value: number)
		makeCold(engine, function(setup)
			setup.Oil = if value > 0 then "Summer" else "Winter"
		end)
	end)
	registerControl(ColdStartTest.FirstColdStartControl, function(engine: Engine, value: number)
		isFirstColdStart = value > 0
		engine.Model:SetAttribute(ColdStartTest.FirstColdStartControl, isFirstColdStart)
		makeCold(engine)
	end)
	registerControl(ColdStartTest.ChokeHelperControl, function(engine: Engine, value: number)
		makeCold(engine, function(setup)
			setup.HasChokeHelper = value > 0
		end)
	end)
	registerControl(ColdStartTest.SoonestCatchControl, function(engine: Engine, value: number)
		makeCold(engine, function(setup)
			setup.SoonestCatch = math.clamp(value, 0, 3)
		end)
	end)
	registerControl(ColdStartTest.MakeColdControl, function(engine: Engine)
		makeCold(engine)
	end)
end

function Module:Init()
	registerPanel()
end

function Module:Start()
	local van, seat = TestVan.build(AREA)
	van:SetAttribute("Uid", VAN_UID)
	van.Parent = workspace
	EngineServerService:Add(
		van,
		seat,
		ColdStart.new(ColdStartTest.StartAir, ColdStartTest.StartCharge),
		table.clone(ColdStartTest.StartSetup)
	)
end

return Module
