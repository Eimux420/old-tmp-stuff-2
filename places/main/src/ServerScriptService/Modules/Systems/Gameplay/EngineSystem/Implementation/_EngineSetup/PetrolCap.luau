--!strict

const CanRules = require("../CanRules")
const Cans = require("../Cans")
const EngineServerService = require("../../SystemPackage/EngineServerService")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

type Engine = EngineServerService.Engine

--[[
	The petrol cap of a van, where whoever holds a jerrycan pours it in. Nobody can take
	petrol out there, so anybody may help anybody's van.
]]
local Module = {}

-- The point on the van's main part where its cap is
const POINT = "petrol_cap"
-- How long the button stays down
const POUR_SECONDS = 4
const NEWS_SECONDS = 5

local function pour(player: Player, engine: Engine)
	local litres = Cans.read(player)
	if litres == nil then
		return
	end
	local pouring = CanRules.pour(litres, engine.Fuel)
	if pouring.No then
		HudServerService:Refuse(player, pouring.No)
		return
	end
	Cans.write(player, pouring.Left)
	EngineServerService:SetFuel(engine, engine.Fuel + pouring.Litres)
	HudServerService:Warn(player, CanRules.Type, "News", CanRules.tell(pouring), NEWS_SECONDS)
end

--[[
	Opens the petrol cap of a vehicle, if it has one.
]]
function Module.open(engine: Engine)
	local block = engine.Model.PrimaryPart
	local cap = if block then block:FindFirstChild(POINT) else nil
	if not (cap and cap:IsA("Attachment")) then
		return
	end
	UseServerService:Add({
		Id = `{CanRules.PourUse}:{EngineServerService:GetUid(engine.Model)}`,
		At = cap,
		Text = CanRules.atVan(CanRules.Size, 0).Text,
		WithFullHands = true,
		Hold = POUR_SECONDS,
		OnUse = function(player: Player)
			pour(player, engine)
		end,
	})
end

return Module
