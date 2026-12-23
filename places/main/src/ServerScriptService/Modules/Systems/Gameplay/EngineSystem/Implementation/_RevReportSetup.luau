--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const RevReport = require("../SystemPackage/RevReport")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)

--[[
	Tells the server how fast the engine that this player drives with really turns,
	so that everybody else hears the same.
]]
local Module = {}

local last: RevReport.Report? = nil
local lastModel: Model? = nil

local function report()
	local engine = EngineClientService:GetDriven()
	local readings = VehicleClientService:GetReadings()
	if engine == nil or readings == nil or engine.State.Phase ~= "Running" then
		last = nil
		return
	end
	if engine.Model ~= lastModel then
		last, lastModel = nil, engine.Model
	end
	local rpm = VehicleClientService:GetEngineRpm(engine.Model, engine.Throttle)
	local now = os.clock()
	if rpm and RevReport.isDue(last, rpm, now) then
		last = { Rpm = rpm, At = now }
		local uid = EngineClientService:GetUid(engine.Model)
		NetClientService:Fire("CarReport", uid, rpm, engine.Throttle, readings.Gear)
	end
end

function Module:Start()
	SchedulerSharedService:Every("RevReport", RevReport.PerSecond, report)
end

return Module
