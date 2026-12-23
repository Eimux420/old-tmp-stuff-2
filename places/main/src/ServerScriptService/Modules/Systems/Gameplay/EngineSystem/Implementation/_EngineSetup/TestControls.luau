--!strict

const ColdStartTest = require("../ColdStartTest")
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const EngineServerService = require("../../SystemPackage/EngineServerService")
const readAir = require("./readAir")

type Engine = EngineServerService.Engine

--[[
	The test panel's changes of an engine, such as a colder morning. They reach
	the engine of the car that the developer sits in, or else the nearest one.
]]
local Module = {}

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

function Module.register()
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
			EngineServerService:Renew(engine, state, setup)
		end
	end)
end

return Module
