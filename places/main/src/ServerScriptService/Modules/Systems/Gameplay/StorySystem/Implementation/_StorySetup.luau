--!strict

const Players = game:GetService("Players")

const BackpackRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackRules"
)
const BackpackServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
)
const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const EconomyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)
const GoalRules = require("../SystemPackage/GoalRules")
const HomeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/HomeServerService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const JobServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
)
const JobSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobSharedService"
)
const LogsRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsRules")
const LogsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const NoteCatalog = require("../SystemPackage/NoteCatalog")
const NotePapers = require("./NotePapers")
const NoteRules = require("../SystemPackage/NoteRules")
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const PlayerBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
)
const PlotServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const ShopServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
)
const StoryDrawer = require("../SystemPackage/StoryDrawer")
const StoryServerService = require("../SystemPackage/StoryServerService")
const StorySharedService = require("../SystemPackage/StorySharedService")
const StoryTest = require("./StoryTest")
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)
const SurvivalSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalSharedService"
)
const ThankYou = require("../SystemPackage/ThankYou")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const hasPower =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/hasPower")

--[[
	Hangs Halvor's notes up on every farm, and tells the story what happens there.
	What the game can't report yet is missing from AddFacts, and no note waits for
	it. It also thanks the owner of a farm once.

	Every player gets their goal card from here. It looks again once a second, because
	a new player's card says something else in the village than at home.
]]
local Module = {}

-- By the part type that somebody buys
const BOUGHT: { [string]: string? } = {
	battery_std = NoteCatalog.bought("battery_std"),
	oilpump = NoteCatalog.bought("oilpump"),
	headgasket = NoteCatalog.bought("headgasket"),
}

const WHEELS = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" }
const BATTERY = "battery"
-- The slots of the Kettu that a note asks for and a part can go into so far
const SLOTS = { BATTERY, "seat_d", unpack(WHEELS) }
-- The same for the engine on its stand
const ENGINE_SLOTS = { "pistons", "cam", "oilpump", "oilpan", "gasket", "head" }

const LOOKS_HZ = 1

-- The note that hangs on each farm now
const hung: { [string]: string? } = {}
-- The farms that can't be saved right now
const unsaved: { [string]: boolean? } = {}
-- Who has eaten, or took a wheel first. "Eat some bread" is over for them.
const isPastBread: { [Player]: boolean? } = {}

-- A coffee is no food.
local function isFood(goodsId: string): boolean
	local food = FoodCatalog.getById(goodsId)
	return food ~= nil and not food.IsDrink
end

-- Which fact it is that somebody bought this, or nil for none.
local function factOf(goodsId: string): string?
	return if isFood(goodsId) then NoteCatalog.Food else BOUGHT[goodsId]
end

-- Opens the card of a player with the note that they read on a paper, or with our
-- thanks.
local function openCard(player: Player, paper: string)
	player:SetAttribute(StorySharedService.PaperAttribute, paper)
	local reads = player:GetAttribute(StorySharedService.ReadsAttribute)
	player:SetAttribute(
		StorySharedService.ReadsAttribute,
		(if typeof(reads) == "number" then reads else 0) + 1
	)
end

local function showThanks(player: Player)
	local farmId = ThingId.farmOfPlayer(player.UserId)
	-- The engine is the last goal.
	local isEngineNext = StoryServerService:GetLine(farmId) ~= nil
	openCard(player, ThankYou.idFor(not unsaved[farmId], isEngineNext))
end

local function farmFor(player: Player): string?
	local farm = FarmServerService:GetFarmOf(player)
	return if farm then farm.Id else nil
end

local function isWheelOnCar(farmId: string): boolean
	local farm = FarmServerService:GetFarm(farmId)
	for _, slot in WHEELS do
		if farm and PartServerService:PartIn(farm.KettuId, slot) then
			return true
		end
	end
	return false
end

local function isStarving(player: Player): boolean
	local bars = SurvivalServerService:GetBars(player)
	return bars ~= nil and Needs.hungerStage(bars) == "Starving"
end

local function placeOf(player: Player, home: MapCatalog.Plot?): GoalRules.Place
	local body = PlayerBody.living(player)
	if body == nil then
		return "Away"
	elseif MapSharedService:IsInVillage(body.Position) then
		return "Village"
	end
	return if home and MapSharedService:FindPlot(body.Position) == home then "Home" else "Away"
end

local function situationOf(player: Player, farmId: string): GoalRules.Situation
	local contents = BackpackServerService:GetContents(player) or {}
	local hasBread = BackpackRules.count(contents, FoodCatalog.First) > 0
	local letters, brought =
		JobServerService:GetLetters(player), LogsServerService:GetBrought(player)
	local home = PlotServerService:PlotOf(farmId)
	return {
		IsSitting = UseServerService:GetState(player) == "Sitting",
		Place = placeOf(player, home),
		Home = if home then home.Name else "",
		HasFood = BackpackRules.hasFood(contents),
		HasFirstBread = hasBread and not isPastBread[player] and not BackpackRules.isBegun(
			contents
		),
		Letters = if letters then #letters else nil,
		IsPayDue = JobServerService:IsPayDue(player),
		HasDoneLetters = JobServerService:HasDone(player, JobSharedService.Letters),
		-- While nobody knows it, nobody is sent to work.
		Cash = EconomyServerService:GetCash(player) or math.huge,
		Logs = if brought then LogsRules.Count - brought else nil,
		NextWork = LogsServerService:GetNextWork(player, os.time()),
	}
end

-- The type of the part in their hands, unless it is broken
local function heldBy(player: Player): string?
	local item = ItemServerService:GetCarried(player)
	if item == nil or ItemSharedService:StateOf(item.Record.c) == "broken" then
		return nil
	end
	return item.Record.t
end

local function lookOf(player: Player, farmId: string): GoalRules.Look
	local isNew = player:GetAttribute(SurvivalSharedService.RookieAttribute) == true
	return {
		IsStarving = isStarving(player),
		Holds = heldBy(player),
		IsWheelOnCar = isWheelOnCar(farmId),
		IsReadyToLower = FarmServerService:IsReadyToLower(farmId),
		Situation = if isNew then situationOf(player, farmId) else nil,
	}
end

local function tellPlayer(player: Player)
	local farmId = farmFor(player)
	local story = if farmId then StoryServerService:GetStory(farmId) else nil
	local goal: GoalRules.Goal? = nil
	if farmId and story then
		local look = lookOf(player, farmId)
		if look.Holds == GoalRules.Wheel and story.note == NoteRules.Wheels then
			isPastBread[player] = true
		end
		goal = StoryServerService:GetGoal(farmId, look)
	end
	-- The second line comes first, so a new goal never stands above an old one.
	player:SetAttribute(StorySharedService.MoreAttribute, if goal then goal.More else nil)
	player:SetAttribute(StorySharedService.LineAttribute, if goal then goal.Words else nil)
	player:SetAttribute(StorySharedService.NoteAttribute, if story then story.note else nil)
end

local function tellEverybody()
	for _, player in Players:GetPlayers() do
		tellPlayer(player)
	end
end

local function hangUp(farmId: string)
	local story = StoryServerService:GetStory(farmId)
	if story == nil or hung[farmId] == story.note then
		return
	end
	local note = story.note
	local function onRead(player: Player)
		openCard(player, note)
	end
	if NotePapers.hang(farmId, NoteRules.current(story), onRead) then
		hung[farmId] = note
	end
end

local function show(farmId: string)
	if FarmServerService:GetFarm(farmId) then
		hangUp(farmId)
		tellEverybody()
	end
end

-- The battery has to give power too, as the dashboard shows it.
local function isDone(carUid: string, slot: string): boolean
	return if slot == BATTERY then hasPower(carUid) else PartServerService:IsTight(carUid, slot)
end

-- A car from a save comes with its parts on, and nobody says so.
local function readSlots(farmId: string)
	local farm = FarmServerService:GetFarm(farmId)
	if farm == nil then
		return
	end
	for _, slot in SLOTS do
		if isDone(farm.KettuId, slot) then
			StoryServerService:Tell(farmId, slot, true)
		end
	end
	for _, slot in ENGINE_SLOTS do
		if farm.StandId and isDone(farm.StandId, slot) then
			StoryServerService:Tell(farmId, slot, true)
		end
	end
end

-- Pay that was still due comes before the farm stands.
local function readLetters(farmId: string)
	for _, player in Players:GetPlayers() do
		if
			ThingId.farmOfPlayer(player.UserId) == farmId
			and JobServerService:HasDone(player, JobSharedService.Letters)
		then
			StoryServerService:Tell(farmId, NoteCatalog.Letters, true)
		end
	end
end

local function onSlotChanged(carUid: string, slot: string)
	local farmId = ThingId.farmOf(carUid)
	local farm = if farmId then FarmServerService:GetFarm(farmId) else nil
	if farm == nil then
		return
	end
	local slots = if carUid == farm.KettuId
		then SLOTS
		elseif carUid == farm.StandId then ENGINE_SLOTS
		else {}
	if table.find(slots, slot) then
		StoryServerService:Tell(farm.Id, slot, isDone(carUid, slot))
		-- A loose wheel is no news for the story, but for the lesson.
		tellEverybody()
	end
end

function Module:Init()
	SaveServerService:AddDrawer(StoryDrawer)
	StoryServerService:SetReader(function(farmId: string): NoteRules.Story?
		return SaveServerService:FarmDrawer(farmId, StoryDrawer)
	end)
	for _, fact in BOUGHT :: { [string]: string } do
		StoryServerService:AddFacts({ fact })
	end
	StoryServerService:AddFacts({ NoteCatalog.Stove, NoteCatalog.Food, NoteCatalog.Letters })
	StoryServerService:AddFacts(SLOTS)
	StoryServerService:AddFacts(ENGINE_SLOTS)
	SaveServerService.SavingFailed:Connect(function(owner: Player, isInTrouble: boolean)
		unsaved[ThingId.farmOfPlayer(owner.UserId)] = if isInTrouble then true else nil
	end)
	SaveServerService.FarmClosed:Connect(function(farmId: string)
		unsaved[farmId] = nil
	end)
	FarmServerService.LeftGlowingKettu:Connect(function(farmId: string, player: Player)
		local isOwner = ThingId.farmOfPlayer(player.UserId) == farmId
		if isOwner and StoryServerService:Thank(farmId) then
			showThanks(player)
		end
	end)
	FarmServerService.ReadyToLowerChanged:Connect(tellEverybody)
	PartServerService.SlotChanged:Connect(onSlotChanged)
	ItemServerService.Moved:Connect(tellEverybody)
	SurvivalServerService.HungerStageChanged:Connect(tellPlayer)
	BackpackServerService.Ate:Connect(function(player: Player, foodId: string)
		if isFood(foodId) then
			isPastBread[player] = true
			tellPlayer(player)
		end
	end)
	StoryServerService.Changed:Connect(show)
	HomeServerService.StoveLit:Connect(function(farmId: string)
		StoryServerService:Tell(farmId, NoteCatalog.Stove, true)
	end)
	ShopServerService.Bought:Connect(function(player: Player, _shopId: string, goodsId: string)
		local fact = factOf(goodsId)
		if fact then
			StoryServerService:Tell(FarmServerService:GetKeeperOf(player), fact, true)
		end
	end)
	JobServerService.Paid:Connect(function(player: Player, jobId: string)
		if jobId == JobSharedService.Letters then
			local farmId = FarmServerService:GetKeeperOf(player)
			StoryServerService:Tell(farmId, NoteCatalog.Letters, true)
		end
	end)
	DevToolsServerService:On(StoryTest.NextNote, function(player: Player)
		local farmId = farmFor(player)
		if farmId then
			StoryServerService:Skip(farmId)
		end
	end)
	DevToolsServerService:On(StoryTest.ThankYou, showThanks)
	FarmServerService.Ready:Connect(function(farmId: string)
		NotePapers.measure(farmId)
		readSlots(farmId)
		readLetters(farmId)
		StoryServerService:Open(farmId)
	end)
	FarmServerService.Gone:Connect(function(farmId: string)
		hung[farmId] = nil
		NotePapers.forget(farmId)
		tellEverybody()
	end)
	Players.PlayerAdded:Connect(tellPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		isPastBread[player] = nil
	end)
end

function Module:Start()
	-- The job board can come later than the farm.
	SchedulerSharedService:Every("NotePapers", LOOKS_HZ, function()
		for _, farm in FarmServerService:GetFarms() do
			hangUp(farm.Id)
		end
	end)
	SchedulerSharedService:Every("Goals", LOOKS_HZ, tellEverybody)
end

return Module
