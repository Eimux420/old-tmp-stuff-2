--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const CanRules = require("./CanRules")
const Cans = require("./Cans")
const Display = require("@self/Display")
const EconomyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
)
const EngineServerService = require("../SystemPackage/EngineServerService")
const FuelRules = require("../SystemPackage/FuelRules")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const PumpButton = require("./PumpButton")
const PumpRules = require("@self/PumpRules")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

--[[
	The petrol pumps. Each fills the tank of the vehicle that stands beside it, or the
	jerrycan of whoever presses its button, for their money. The map puts them up.
]]
local Module = {}

const PRICE = Prices.Fees.Petrol
const PRICE_LINE = `{PRICE} D a litre`
-- Studs from the middle of a pump down to the place of its buttons. They float a little
-- over that, and without this they would lie on the numbers.
const DOWN = 1.4
const REACH = 8
const NUMBERS_HZ = 10
-- What the pump asks and what it sold share one warning, so an answered question goes.
const WARNING = "petrol-pump"
const QUESTION_SECONDS = 6
const NEWS_SECONDS = 5
-- Seconds in which another press is a yes to what the pump asked. The pause keeps a
-- double press from answering a question that nobody has read yet.
const ASKS_FOR = 20
const PAUSE = 1

const displays: { Display.Display } = {}
-- What the pump last asked a player about, and when
const asked: { [Player]: { What: string, At: number }? } = {}

-- Whether a player said yes to spending all they have on this.
local function hasSaidYes(player: Player, what: string, question: string): boolean
	local now, last = os.clock(), asked[player]
	local since = if last and last.What == what then now - last.At else math.huge
	if since > ASKS_FOR then
		asked[player] = { What = what, At = now }
		HudServerService:Warn(player, WARNING, "Refusal", question, QUESTION_SECONDS)
		return false
	elseif since < PAUSE then
		return false
	end
	asked[player] = nil
	return true
end

-- Sells a player what still goes into this, and gives how many litres that is.
local function sell(player: Player, what: string, room: number, display: Display.Display): number
	local answer = PumpRules.sell(what, room, PRICE, EconomyServerService:GetCash(player))
	if answer.No then
		HudServerService:Refuse(player, answer.No)
	elseif answer.Ask and not hasSaidYes(player, what, answer.Ask) then
		return 0
	elseif EconomyServerService:TryPay(player, answer.Cost) then
		Display.run(display, answer.Litres, answer.Cost)
		local words = PumpRules.describe(answer)
		HudServerService:Warn(player, WARNING, "News", words, NEWS_SECONDS)
		return answer.Litres
	end
	return 0
end

local function fillUp(player: Player, place: Vector3, display: Display.Display)
	local van = PumpButton.findVan(player, place)
	local engine = if van then EngineServerService:Find(van) else nil
	if engine == nil then
		HudServerService:Refuse(player, PumpButton.TooFar)
		return
	end
	local litres = sell(player, "tank", FuelRules.Tank - engine.Fuel, display)
	if litres > 0 then
		EngineServerService:SetFuel(engine, engine.Fuel + litres)
	end
end

local function fillCan(player: Player, display: Display.Display)
	local inside = Cans.read(player)
	if inside then
		local litres = sell(player, "jerrycan", CanRules.Size - inside, display)
		if litres > 0 then
			Cans.write(player, inside + litres)
		end
	end
end

local function addPlace(body: BasePart, name: string): Attachment
	local place = Instance.new("Attachment")
	place.Name = name
	place.Position = Vector3.new(0, -DOWN, 0)
	place.Parent = body
	return place
end

local function open(pump: Instance)
	local body = if pump:IsA("Model") then pump.PrimaryPart else nil
	local plate = pump:FindFirstChild("Display")
	assert(body and plate and plate:IsA("BasePart"), "a petrol pump needs a body and a Display")
	local display = Display.new(plate, PRICE_LINE)
	table.insert(displays, display)
	local place = addPlace(body, "ButtonPlace")
	UseServerService:Add({
		Id = `{PumpButton.Use}:{#displays}`,
		At = place,
		Text = PumpButton.Text,
		Reach = REACH,
		OnUse = function(player: Player)
			fillUp(player, place.WorldPosition, display)
		end,
	})
	UseServerService:Add({
		Id = `{CanRules.FillUse}:{#displays}`,
		At = addPlace(body, "JerrycanPlace"),
		Text = CanRules.FillText,
		Reach = REACH,
		WithFullHands = true,
		OnUse = function(player: Player)
			fillCan(player, display)
		end,
	})
end

function Module:Init()
	CollectionService:GetInstanceAddedSignal(MapSharedService.PetrolPumpTag):Connect(open)
	for _, pump in CollectionService:GetTagged(MapSharedService.PetrolPumpTag) do
		open(pump)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		asked[player] = nil
	end)
end

function Module:Start()
	SchedulerSharedService:Every("PetrolPumps", NUMBERS_HZ, function(dt: number)
		for _, display in displays do
			Display.step(display, dt)
		end
	end)
end

return Module
