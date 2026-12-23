--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

const ColdStartTest = require("../ColdStartTest")
const EngineServerService = require("../../SystemPackage/EngineServerService")

type Engine = EngineServerService.Engine

--[[
	The controls of the test panel, which make the morning colder or the battery
	weaker. Only a tester's reach their engine.
]]
local Module = {}

-- The battery that the panel has set for an engine, in % of a full one
const charges: { [Engine]: number } = setmetatable({}, { __mode = "k" }) :: any

-- A change of the morning always brings back a cold engine, so every start is
-- a fair one to compare.
local function makeCold(engine: Engine, change: ((setup: ColdStart.Setup) -> ())?)
	local setup = table.clone(engine.Setup)
	if change then
		change(setup)
	end
	local charge = charges[engine] or ColdStartTest.StartCharge
	local state = ColdStart.new(setup.Air, charge, {
		Choke = engine.State.Choke,
		IsFirstColdStart = engine.Model:GetAttribute(ColdStartTest.FirstColdStartControl) == true,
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

function Module.register()
	registerControl(ColdStartTest.AirControl, function(engine: Engine, value: number)
		makeCold(engine, function(setup)
			setup.Air = math.clamp(value, ColdStartTest.ColdestAir, ColdStartTest.WarmestAir)
		end)
	end)
	registerControl(ColdStartTest.ChargeControl, function(engine: Engine, value: number)
		local charge = math.clamp(value, 0, 100)
		charges[engine] = charge
		-- A weaker battery than the game ever has stays as weak as the tester
		-- wants it.
		engine.LeastCharge = math.min(ColdStartTest.LeastCharge, charge)
		makeCold(engine)
	end)
	registerControl(ColdStartTest.SummerOilControl, function(engine: Engine, value: number)
		makeCold(engine, function(setup)
			setup.Oil = if value > 0 then "Summer" else "Winter"
		end)
	end)
	registerControl(ColdStartTest.FirstColdStartControl, function(engine: Engine, value: number)
		engine.Model:SetAttribute(ColdStartTest.FirstColdStartControl, value > 0)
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

return Module
