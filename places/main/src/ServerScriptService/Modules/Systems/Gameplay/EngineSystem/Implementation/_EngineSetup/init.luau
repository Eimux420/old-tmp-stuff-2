--!strict

const Players = game:GetService("Players")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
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

local count = 0

local function getDriver(engine: Engine): Player?
	local occupant = engine.Seat.Occupant
	return if occupant then Players:GetPlayerFromCharacter(occupant.Parent) else nil
end

local function getDrawer(player: Player): EngineDrawer.Starts?
	return SaveServerService:PlayerDrawer(player, EngineDrawer)
end

-- The first start of a new player's life works within three tries (file 01,
-- section 7.4).
local function onDriverChanged(engine: Engine)
	local driver = getDriver(engine)
	if not driver or engine.State.Phase == "Running" then
		return
	end
	local starts = getDrawer(driver)
	local isFirst = starts ~= nil and not starts.hasStarted
	engine.State.FirstTry = if isFirst then math.max(engine.State.FirstTry, 1) else 0
end

local function onCaught(engine: Engine)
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
	count += 1
	model:SetAttribute("Uid", `van{count}`)
	local engine = EngineServerService:Add(
		model,
		seat,
		ColdStart.new(ColdStartTest.StartAir, ColdStartTest.StartCharge),
		table.clone(ColdStartTest.StartSetup)
	)
	engine.LeastCharge = ColdStartTest.LeastCharge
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

return Module
