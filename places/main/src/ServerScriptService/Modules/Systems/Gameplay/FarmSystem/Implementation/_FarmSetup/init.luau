--!strict

const Players = game:GetService("Players")

const Arrival = require("@self/Arrival")
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const FarmBuilder = require("@self/FarmBuilder")
const FarmLayout = require("./FarmLayout")
const FarmServerService = require("../SystemPackage/FarmServerService")
const FarmTest = require("./FarmTest")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const OnceHere = require("@self/OnceHere")
const PlayerBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const ShopServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
)
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)
const buildOrSendOut = require("@self/buildOrSendOut")
const farewell = require("@self/farewell")

const PLOT = "Farm1"
-- What the engine still needs that is not in the box MOTOR
const MIRJAS_ENGINE_PARTS = { "oilpump", "headgasket" }
const SHOP = "mirja"
-- Seconds that a farm is gone when it leaves and comes back
const AWAY = 2
-- Long enough to read it once the screen is light again
const NEWS_SECONDS = 10

--[[
	Builds the farm of the first player on farm 1, from its record, and takes it
	away when it closes. Everybody else is a guest there. When the first one
	leaves, the next farm that is open gets the plot.
]]
local Module = {}

local folder: Folder
local plot: MapCatalog.Plot
-- The open farms, in the order they came. The first one has the plot.
local openFarms: { string } = {}
local owners: { [string]: Player? } = {}
local onPlot: string? = nil
-- Builds the farm on the plot as soon as it can
local building: thread? = nil

local function isWaiting(): boolean
	return building ~= nil and coroutine.status(building) == "suspended"
end

local function build(farmId: string)
	buildOrSendOut(farmId, owners[farmId], function()
		FarmBuilder.build(farmId, plot, folder)
	end)
end

-- Gives the plot to the farm that came first, unless it has one.
local function fillPlot()
	local farmId = openFarms[1]
	if onPlot or farmId == nil then
		return
	end
	onPlot = farmId
	building = task.spawn(function()
		Arrival.waitForGroundAsync(FarmLayout.getFrame(plot))
		build(farmId)
	end)
end

-- Tells everybody who stays why they are on another farm, once they are there.
-- Whose it is shows only then: the next save may still be opening.
local function sayFarewell(leaver: Player)
	local name = leaver.DisplayName
	for _, player in Players:GetPlayers() do
		if player == leaver then
			continue
		end
		OnceHere.tell(player, function()
			local owner = if onPlot then owners[onPlot] else nil
			if owner then
				local other = if player == owner then nil else owner.DisplayName
				local words = farewell(name, other)
				HudServerService:Warn(player, "farm-gone", "News", words, NEWS_SECONDS)
			end
		end)
	end
end

local function onFarmClosed(farmId: string)
	local leaver = owners[farmId]
	owners[farmId] = nil
	local index = table.find(openFarms, farmId)
	if index then
		table.remove(openFarms, index)
	end
	if onPlot ~= farmId then
		return
	end
	-- One that never had to wait is done by now.
	if building and isWaiting() then
		task.cancel(building)
	end
	building = nil
	FarmBuilder.takeAway(farmId)
	onPlot = nil
	if leaver then
		sayFarewell(leaver)
	end
	-- Later, because the other systems still take away what is theirs
	task.defer(fillPlot)
end

-- The farm leaves as if its player had left, and comes back from its record.
local function comeBack(farmId: string)
	if onPlot ~= farmId or isWaiting() then
		return
	end
	SaveServerService.FarmSaving:Fire(farmId)
	FarmBuilder.takeAway(farmId)
	building = task.delay(AWAY, build, farmId)
end

function Module:Init()
	folder = Instance.new("Folder")
	folder.Name = "Farms"
	folder.Parent = workspace
	for _, candidate in MapSharedService:GetPlots() do
		if candidate.Id == PLOT then
			plot = candidate
		end
	end
	FarmServerService:SetKeeper({ ComeBack = comeBack, BringVanHome = FarmBuilder.bringVanHome })
	SaveServerService.FarmOpened:Connect(function(farmId: string, owner: Player)
		owners[farmId] = owner
		table.insert(openFarms, farmId)
		fillPlot()
	end)
	SaveServerService.FarmClosed:Connect(onFarmClosed)
	Players.PlayerRemoving:Connect(OnceHere.forget)

	DevToolsServerService:On(FarmTest.ComeBack, function()
		if onPlot then
			FarmServerService:ComeBack(onPlot)
		end
	end)
	DevToolsServerService:On(FarmTest.VanHome, function()
		if onPlot then
			FarmServerService:BringVanHome(onPlot)
		end
	end)
	DevToolsServerService:On(FarmTest.ToBarn, function(player: Player)
		if onPlot then
			local barn = FarmLayout.getFrame(plot) * FarmLayout.Barn
			bringPlayerAsync(player, barn * FarmLayout.InBarn)
		end
	end)
	DevToolsServerService:On(FarmTest.EngineParts, function(player: Player)
		local root = PlayerBody.living(player)
		local farm = if onPlot then FarmServerService:GetFarm(onPlot) else nil
		if root == nil or farm == nil then
			return
		end
		for number, partType in MIRJAS_ENGINE_PARTS do
			local before = root.CFrame * CFrame.new(number * 1.6 - 2.4, -1, -3)
			ItemServerService:Add(farm.Id, { Type = partType, At = before })
			-- So the note that asks for them counts them too
			ShopServerService.Bought:Fire(player, SHOP, partType)
		end
	end)
end

return Module
