--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

--[[
	The van's engine as it comes into the world, and what the test panel can
	change about it.
]]
local Module = {}

-- °C in the specs. In the game the clock tells the air.
Module.StartAir = -10
Module.StartCharge = 100
-- In Phase 1 the battery never gets weaker than this.
Module.LeastCharge = 50
Module.StartSetup = {
	Air = Module.StartAir,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 1,
} :: ColdStart.Setup

export type Morning = { Air: number, Charge: number }

-- One button for each kind of start that has to feel different
Module.Mornings = {
	Easy = { Air = -5, Charge = 100 },
	Normal = { Air = -20, Charge = 100 },
	Hard = { Air = -30, Charge = 65 },
	["Too slow"] = { Air = -20, Charge = 30 },
	["Dead battery"] = { Air = -30, Charge = 25 },
	Floods = { Air = 0, Charge = 100 },
} :: { [string]: Morning? }

Module.WarmEngine = "Warm engine"
Module.ColdEngine = "Cold engine"
Module.FirstStart = "First start"
Module.ChokeHelper = "Choke helper"

-- The command of the test panel. Its argument is one of the changes.
Module.Command = "Engine"
Module.Changes = {
	Module.WarmEngine,
	Module.ColdEngine,
	"Easy",
	"Normal",
	"Hard",
	"Too slow",
	"Dead battery",
	"Floods",
	Module.FirstStart,
	Module.ChokeHelper,
}

-- Litres in the tank for each of its buttons. The last drops run out in less than a
-- minute.
Module.TankCommand = "Tank"
Module.TankChanges = { "Full tank", "Low tank", "Last drops" }
Module.Tanks = {
	["Full tank"] = 50,
	["Low tank"] = 6,
	["Last drops"] = 0.1,
} :: { [string]: number? }

-- Litres in the jerrycan that each of these puts into the developer's hands
Module.CanCommand = "Jerrycan"
Module.CanChanges = { "Full jerrycan", "Empty jerrycan" }
Module.Cans = {
	["Full jerrycan"] = 10,
	["Empty jerrycan"] = 0,
} :: { [string]: number? }

-- Takes the nearest van and the developer to the petrol pump.
Module.PumpCommand = "Pump"
Module.ToPump = "Van to the pump"

-- On an engine's model while a developer tries the first start with it, which
-- they had long ago
Module.FirstStartAttribute = "TriesFirstStart"

-- On an engine's model while the air of a test morning is around it, and not the
-- clock's
Module.TestAirAttribute = "HasTestAir"

-- °C of an engine that has been driven for a while
const WARM = 80

--[[
	The engine that this change makes of an old one, with its setup, or nil when
	there is no such change. It is always switched off, so every start is a fair
	one to compare.
]]
function Module.change(
	change: string,
	state: ColdStart.State,
	setup: ColdStart.Setup
): (ColdStart.State?, ColdStart.Setup?)
	local newSetup = table.clone(setup)
	local charge = state.Charge
	local isFirst = false
	local temperature: number? = nil
	local morning = Module.Mornings[change]
	if morning then
		newSetup.Air = morning.Air
		charge = morning.Charge
	elseif change == Module.WarmEngine then
		temperature = WARM
		charge = Module.StartCharge
	elseif change == Module.ColdEngine then
		charge = Module.StartCharge
	elseif change == Module.FirstStart then
		isFirst = true
	elseif change == Module.ChokeHelper then
		newSetup.HasChokeHelper = not setup.HasChokeHelper
	else
		return nil, nil
	end
	local new = ColdStart.new(temperature or newSetup.Air, charge, {
		Choke = if temperature then 0 else state.Choke,
		IsFirstColdStart = isFirst,
	})
	return new, newSetup
end

return Module
