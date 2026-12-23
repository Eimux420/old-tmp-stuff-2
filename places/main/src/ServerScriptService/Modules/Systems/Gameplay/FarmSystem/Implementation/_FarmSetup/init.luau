--!strict

const Players = game:GetService("Players")

const Arrival = require("@self/Arrival")
const ArrivalSigns = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalSigns"
)
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const FarmBuilder = require("@self/FarmBuilder")
const FarmLayout = require("./FarmLayout")
const FarmServerService = require("../SystemPackage/FarmServerService")
const FarmTest = require("./FarmTest")
const FreeFarm = require("@self/FreeFarm")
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
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
const PlayerBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
)
const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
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
const newRest =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/newRest")
const ridersOf = require("../SystemPackage/ridersOf")

-- What the engine still needs that is not in the box MOTOR
const MIRJAS_ENGINE_PARTS = { "oilpump", "headgasket" }
const SHOP = "mirja"
-- Seconds that a farm is gone when it leaves and comes back
const AWAY = 2
-- Long enough to read it once the screen is light again
const NEWS_SECONDS = 10
-- Seconds that a farm stays after its owner has left, so friends can get out of its
-- cars, and an owner who lost the connection finds it again (file 00)
const STAY = 120
const OWNER_LEFT = "Its owner has left, so nobody can work on this car any more"

--[[
	Builds the farm of every player who has a plot, from its record, and takes it
	away when it closes. Everybody else is a guest until a plot gets free
	(PlotServerService). A plot that nobody has shows a free farm.
]]
local Module = {}

-- A plot with a farm on it, or with one that is about to stand there
type Site = {
	Plot: MapCatalog.Plot,
	-- Builds the farm as soon as it can
	Building: thread?,
}

local folder: Folder
-- The owner of every farm whose save is open
local owners: { [string]: Player? } = {}
local sites: { [string]: Site? } = {}

local function isWaiting(site: Site): boolean
	return site.Building ~= nil and coroutine.status(site.Building) == "suspended"
end

local function build(farmId: string, site: Site)
	buildOrSendOut(farmId, owners[farmId], function()
		FreeFarm.takeAway(site.Plot.Id)
		FarmBuilder.build(farmId, site.Plot, folder, newRest())
	end)
	-- Who is somewhere already was a guest until now, and nobody moves them.
	local owner = owners[farmId]
	if
		owner
		and owner.Parent
		and FarmServerService:GetFarm(farmId)
		and owner:GetAttribute(ArrivalSigns.Place)
	then
		local words = `Your own farm is here now: {site.Plot.Name}.`
		HudServerService:Warn(owner, "farm-given", "News", words, NEWS_SECONDS)
	end
end

-- Builds a farm once its save is open and it has a plot. Both can come first.
local function settle(farmId: string)
	local plot = PlotServerService:PlotOf(farmId)
	if owners[farmId] == nil or plot == nil or sites[farmId] then
		return
	end
	local site: Site = { Plot = plot, Building = nil }
	sites[farmId] = site
	PlotServerService:Keep(farmId, true)
	site.Building = task.spawn(function()
		Arrival.waitForGroundAsync(FarmLayout.getFrame(plot))
		build(farmId, site)
	end)
end

-- Shows a plot as a free farm, if nobody has got it before its land is there.
local function showFreeAsync(plot: MapCatalog.Plot)
	Arrival.waitForGroundAsync(FarmLayout.getFrame(plot))
	if table.find(PlotServerService:GetFree(), plot) then
		FreeFarm.put(plot, folder, newRest())
	end
end

local function isOnPlot(player: Player, plot: MapCatalog.Plot): boolean
	local character = player.Character
	return character ~= nil and MapSharedService:FindPlot(character:GetPivot().Position) == plot
end

-- The farm stays for a while without its owner. What friends do to its cars now
-- would be lost, so they can't (Init), and they read that it will go.
local function onFarmLeft(farmId: string, leaver: Player)
	PlotServerService:StopHosting(farmId)
	local site = sites[farmId]
	if site == nil then
		return
	end
	local riders = ridersOf(farmId)
	for _, player in Players:GetPlayers() do
		if
			player ~= leaver
			and (
				PlotServerService:HomeOf(player) == farmId
				or table.find(riders, player)
				or isOnPlot(player, site.Plot)
			)
		then
			local words = `{leaver.DisplayName} has left. Their farm and van go in two minutes, `
				.. "and nobody can work on their cars any more."
			HudServerService:Warn(player, "farm-left", "News", words, NEWS_SECONDS)
		end
	end
end

-- Tells a guest who came after the owner had left that the farm won't stay.
local function tellIfGoing(player: Player)
	local home = PlotServerService:HomeOf(player)
	local owner = owners[home]
	if owner and SaveServerService:HasLeft(home) then
		local words =
			`{owner.DisplayName} has left, so this farm goes soon. Then you get another one.`
		HudServerService:Warn(player, "farm-left", "News", words, NEWS_SECONDS)
	end
end

-- Tells the guests of a farm, and whoever sat in its van, why they are on another
-- one, once they are there. Whose it is shows only then: the next save may still be
-- opening.
local function sayFarewell(farmId: string, leaver: Player, riders: { Player })
	local name = leaver.DisplayName
	for _, player in Players:GetPlayers() do
		local isGuest = PlotServerService:HomeOf(player) == farmId
		if player == leaver or not (isGuest or table.find(riders, player)) then
			continue
		end
		OnceHere.tell(player, function()
			local home = PlotServerService:HomeOf(player)
			local owner = owners[home]
			if owner and home ~= farmId then
				local other = if player == owner then nil else owner.DisplayName
				-- An owner who is back early has opened the farm again by now.
				local words = farewell(name, other, owners[farmId] ~= nil)
				HudServerService:Warn(player, "farm-gone", "News", words, NEWS_SECONDS)
			end
			tellIfGoing(player)
		end)
	end
end

local function onFarmClosed(farmId: string)
	local leaver, site = owners[farmId], sites[farmId]
	owners[farmId], sites[farmId] = nil, nil
	if site == nil then
		return
	end
	-- One that never had to wait is done by now.
	if site.Building and isWaiting(site) then
		task.cancel(site.Building)
	end
	local riders = ridersOf(farmId)
	FarmBuilder.takeAway(farmId)
	if leaver then
		sayFarewell(farmId, leaver, riders)
	end
	-- Later, because the other systems still take away what is theirs. By then it may
	-- have opened again.
	task.defer(function()
		if sites[farmId] == nil then
			PlotServerService:Keep(farmId, false)
		end
	end)
end

-- The farm leaves as if its player had left, and comes back from its record.
local function comeBack(farmId: string)
	local site = sites[farmId]
	if site == nil or isWaiting(site) then
		return
	end
	SaveServerService.FarmSaving:Fire(farmId)
	FarmBuilder.takeAway(farmId)
	site.Building = task.delay(AWAY, build, farmId, site)
end

function Module:Init()
	folder = Instance.new("Folder")
	folder.Name = "Farms"
	folder.Parent = workspace
	FarmServerService:SetKeeper({ ComeBack = comeBack, BringVanHome = FarmBuilder.bringVanHome })
	PlotServerService.Given:Connect(settle)
	PlotServerService.Freed:Connect(showFreeAsync)
	SaveServerService.FarmOpened:Connect(function(farmId: string, owner: Player)
		owners[farmId] = owner
		PlotServerService:Come(owner)
		settle(farmId)
	end)
	SaveServerService:SetStay(STAY)
	SaveServerService.FarmLeft:Connect(onFarmLeft)
	SaveServerService.FarmClosed:Connect(onFarmClosed)
	Permissions:SetRule(function(_player: Player, action: Permissions.Action, farmId: string)
		if action == "Use" or not SaveServerService:HasLeft(farmId) then
			return true, nil
		end
		return false, OWNER_LEFT
	end)
	local function onPlayerAdded(player: Player)
		PlotServerService:Come(player)
		OnceHere.tell(player, function()
			tellIfGoing(player)
		end)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		OnceHere.forget(player)
		-- Later, so the save system has let go of their farm.
		task.defer(PlotServerService.Leave, PlotServerService, player)
	end)

	DevToolsServerService:On(FarmTest.ComeBack, function(player: Player)
		FarmServerService:ComeBack(PlotServerService:HomeOf(player))
	end)
	DevToolsServerService:On(FarmTest.VanHome, function(player: Player)
		FarmServerService:BringVanHome(PlotServerService:HomeOf(player))
	end)
	DevToolsServerService:On(FarmTest.ToBarn, function(player: Player)
		local farm = FarmServerService:GetFarmOf(player)
		if farm then
			local barn = farm.Frame * FarmLayout.Barn
			bringPlayerAsync(player, barn * FarmLayout.InBarn)
		end
	end)
	DevToolsServerService:On(FarmTest.EngineParts, function(player: Player)
		local root = PlayerBody.living(player)
		local farm = FarmServerService:GetFarmOf(player)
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

function Module:Start()
	for _, plot in PlotServerService:GetFree() do
		task.spawn(showFreeAsync, plot)
	end
end

return Module
