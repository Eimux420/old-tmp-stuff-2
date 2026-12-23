--!strict

const Players = game:GetService("Players")

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const HomeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/HomeServerService"
)
const NoteCatalog = require("../SystemPackage/NoteCatalog")
const NotePapers = require("./NotePapers")
const NoteRules = require("../SystemPackage/NoteRules")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const ShopServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
)
const StoryDrawer = require("../SystemPackage/StoryDrawer")
const StoryServerService = require("../SystemPackage/StoryServerService")
const StorySharedService = require("../SystemPackage/StorySharedService")
const StoryTest = require("./StoryTest")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

--[[
	Hangs Halvor's notes up on every farm, and tells the story what happens there.
	What the game can't report yet is missing from AddFacts, and no note waits for
	it.
]]
local Module = {}

-- By the part type that somebody buys
const BOUGHT: { [string]: string? } = {
	battery_std = NoteCatalog.bought("battery_std"),
	oilpump = NoteCatalog.bought("oilpump"),
	headgasket = NoteCatalog.bought("headgasket"),
}

-- The note that hangs on each farm now
const hung: { [string]: string? } = {}

local function countRead(player: Player)
	local reads = player:GetAttribute(StorySharedService.ReadsAttribute)
	player:SetAttribute(
		StorySharedService.ReadsAttribute,
		(if typeof(reads) == "number" then reads else 0) + 1
	)
end

local function show(farmId: string)
	local story = StoryServerService:GetStory(farmId)
	if story == nil or FarmServerService:GetFarm(farmId) == nil then
		return
	end
	if hung[farmId] ~= story.note then
		hung[farmId] = story.note
		NotePapers.hang(farmId, NoteRules.current(story), countRead)
	end
	local line = StoryServerService:GetLine(farmId)
	for _, player in Players:GetPlayers() do
		if ThingId.farmOfPlayer(player.UserId) == farmId then
			player:SetAttribute(StorySharedService.LineAttribute, line)
			player:SetAttribute(StorySharedService.NoteAttribute, story.note)
		end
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
	StoryServerService:AddFacts({ NoteCatalog.Stove })
	StoryServerService.Changed:Connect(show)
	HomeServerService.StoveLit:Connect(function(farmId: string)
		StoryServerService:Tell(farmId, NoteCatalog.Stove, true)
	end)
	ShopServerService.Bought:Connect(function(player: Player, _shopId: string, goodsId: string)
		local fact = BOUGHT[goodsId]
		if fact then
			StoryServerService:Tell(ThingId.farmOfPlayer(player.UserId), fact, true)
		end
	end)
	DevToolsServerService:On(StoryTest.NextNote, function(player: Player)
		StoryServerService:Skip(ThingId.farmOfPlayer(player.UserId))
	end)
	FarmServerService.Ready:Connect(function(farmId: string)
		StoryServerService:Open(farmId)
	end)
	FarmServerService.Gone:Connect(function(farmId: string)
		hung[farmId] = nil
		NotePapers.take(farmId)
	end)
end

return Module
