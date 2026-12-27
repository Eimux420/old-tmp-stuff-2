--!strict

const CollectionService = game:GetService("CollectionService")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const ColdStartTest = require("../ColdStartTest")
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const EngineServerService = require("../../SystemPackage/EngineServerService")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)
const readAir = require("./readAir")

type Engine = EngineServerService.Engine

--[[
	The test panel's changes of an engine, such as a colder morning. They reach
	the engine of the car that the developer sits in, or else the nearest one.
]]
local Module = {}

-- From the foot of a petrol pump, which looks at the street: where the van stands at
-- the edge of it, and where the developer stands beside the pump
const VAN_AT_PUMP = CFrame.new(0, 1, -8.5) * CFrame.Angles(0, math.pi / 2, 0)
const MAN_AT_PUMP = CFrame.new(3.5, 4, -2.5)

-- The engines that the panel has changed. An engine that is gone goes from here
-- by itself.
const changed: { [Engine]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function findEngine(player: Player): Engine?
	local character = player.Character
	if character == nil then
		return nil
	end
	local place = character:GetPivot().Position
	local nearest: Engine? = nil
	local shortest = math.huge
	for _, engine in EngineServerService:GetEngines() do
		local occupant = engine.Seat.Occupant
		if occupant and occupant.Parent == character then
			return engine
		end
		local distance = (engine.Seat.Position - place).Magnitude
		if distance < shortest then
			nearest, shortest = engine, distance
		end
	end
	return nearest
end

--[[
	Makes an engine that the panel changed a usual one again, for a driver who is no
	developer. A running one goes on running.
]]
function Module.undo(engine: Engine)
	if not changed[engine] then
		return
	end
	changed[engine] = nil
	engine.LeastCharge = ColdStartTest.LeastCharge
	engine.Model:SetAttribute(ColdStartTest.TestAirAttribute, nil)
	engine.Model:SetAttribute(ColdStartTest.FirstStartAttribute, nil)
	local setup = table.clone(ColdStartTest.StartSetup)
	setup.Air = readAir()
	if engine.State.Phase == "Running" then
		engine.Setup = setup
		EngineServerService:WriteSetup(engine.Model, setup)
	else
		local state = ColdStart.new(setup.Air, ColdStartTest.StartCharge)
		EngineServerService:Renew(engine, state, setup)
	end
end

local function bringToPumpAsync(player: Player)
	local engine = findEngine(player)
	local pump = CollectionService:GetTagged(MapSharedService.PetrolPumpTag)[1]
	if engine and pump and pump:IsA("Model") then
		local foot = pump:GetPivot()
		-- They have to be out of the van before it can move.
		if bringPlayerAsync(player, foot * MAN_AT_PUMP) then
			local uid = EngineServerService:GetUid(engine.Model)
			VehicleServerService:Move(uid, foot * VAN_AT_PUMP)
		end
	end
end

function Module.register()
	DevToolsServerService:On(ColdStartTest.PumpCommand, function(player: Player)
		task.spawn(bringToPumpAsync, player)
	end)
	DevToolsServerService:On(ColdStartTest.Command, function(player: Player, change: string?)
		local engine = findEngine(player)
		if engine == nil or change == nil then
			return
		end
		local isMorning = ColdStartTest.Mornings[change] ~= nil
		local isRealAir = change == ColdStartTest.WarmEngine or change == ColdStartTest.ColdEngine
		if isRealAir then
			engine.Setup.Air = readAir()
		end
		if isMorning or isRealAir then
			engine.Model:SetAttribute(
				ColdStartTest.TestAirAttribute,
				if isMorning then true else nil
			)
		end
		local state, setup = ColdStartTest.change(change, engine.State, engine.Setup)
		if state and setup then
			-- A weaker battery than the game ever has stays that weak.
			engine.LeastCharge = math.min(ColdStartTest.LeastCharge, state.Charge)
			engine.Model:SetAttribute(
				ColdStartTest.FirstStartAttribute,
				if change == ColdStartTest.FirstStart then true else nil
			)
			changed[engine] = true
			EngineServerService:Renew(engine, state, setup)
		end
	end)
	DevToolsServerService:On(ColdStartTest.TankCommand, function(player: Player, change: string?)
		local engine = findEngine(player)
		local litres = if change then ColdStartTest.Tanks[change] else nil
		if engine and litres then
			EngineServerService:SetFuel(engine, litres)
		end
	end)
end

return Module
