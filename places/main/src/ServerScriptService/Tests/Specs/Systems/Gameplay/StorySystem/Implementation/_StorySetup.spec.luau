--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)
const ThankYou =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/ThankYou")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

const OWNER, GUEST = { UserId = 1 } :: any, { UserId = 2 } :: any
-- Whoever has the other plot, so that the guest is one
const NEIGHBOUR = { UserId = 3 } :: any
const FARM = ThingId.farmOfPlayer(1)
const KETTU = `{FARM}.2`
const STAND = `{FARM}.engine`

local story: NoteRules.Story
-- Each spec has services of its own, which start empty.
local BackpackServerService: any
local EconomyServerService: any
local FarmServerService: any
local ItemServerService: any
local JobServerService: any
local LogsServerService: any
local PartServerService: any
local ShopServerService: any
local StoryServerService: any
local SurvivalServerService: any
-- What each player has in the backpack
local food: { any }
-- What lies in the Kettu's battery place, and whether all in the car is tight
local battery: any
local isTight: boolean

local function addFarm()
	FarmServerService:Add({
		Id = FARM,
		PlotId = "Farm1",
		Frame = CFrame.identity,
		Model = Instance.new("Folder"),
		KettuId = KETTU,
		VanId = `{FARM}.1`,
		StandId = STAND,
	})
end

-- A player, and what stood on each card that opened for them
local function newReader(userId: number): (any, { string })
	local attributes: { [string]: any } = {}
	local cards: { string } = {}
	local reader = {
		UserId = userId,
		GetAttribute = function(_, name: string): any
			return attributes[name]
		end,
		SetAttribute = function(_, name: string, value: any)
			attributes[name] = value
			if name == "StoryReads" then
				table.insert(cards, attributes.StoryPaper)
			end
		end,
	}
	return reader, cards
end

describe("The story's setup", function()
	beforeEach(function()
		jest.resetModules()
		BackpackServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
		)
		EconomyServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
		)
		FarmServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
		)
		ItemServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
		)
		JobServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
		)
		LogsServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsServerService"
		)
		PartServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
		)
		ShopServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/ShopServerService"
		)
		StoryServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StoryServerService"
		)
		SurvivalServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
		)
		local setup: any = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/Implementation/_StorySetup"
		)
		setup:Init()
		story = NoteRules.new()
		StoryServerService:SetReader(function(farmId: string): NoteRules.Story?
			return if farmId == FARM then story else nil
		end)
		local plots = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PlotSystem/SystemPackage/PlotServerService"
		)
		for _, player in { OWNER, NEIGHBOUR, GUEST } do
			plots:Come(player)
		end
		food = {}
		BackpackServerService.GetContents = function()
			return food
		end
		JobServerService.IsPayDue = function()
			return false
		end
		JobServerService.HasDone = function()
			return false
		end
		EconomyServerService.GetCash = function()
			return 300
		end
		LogsServerService.GetBrought = function()
			return nil
		end
		LogsServerService.GetNextWork = function()
			return nil
		end
		battery, isTight = nil, false
		PartServerService.IsTight = function(_, _carUid: string, slot: string): boolean
			return isTight and (slot ~= "battery" or battery ~= nil)
		end
		PartServerService.PartIn = function(_, _carUid: string, slot: string): string?
			return if slot == "battery" and battery then "part" else nil
		end
		ItemServerService.Read = function(): any
			return battery
		end
		addFarm()
	end)

	it("opens the card with the note of the paper that somebody reads", function()
		local papers: any = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/Implementation/NotePapers"
		)
		local read: any
		papers.hang = function(_farmId: string, _note: any, onRead: any): boolean
			read = onRead
			return true
		end
		story.note = "shop"
		StoryServerService.Changed:Fire(FARM)
		-- The neighbour's own farm has another note.
		local neighbour, cards = newReader(NEIGHBOUR.UserId)
		neighbour:SetAttribute("StoryNote", "stove")

		read(neighbour)
		read(neighbour)

		expect(cards).toEqual({ "shop", "shop" })
		expect(neighbour:GetAttribute("StoryReads")).toBe(2)
		expect(neighbour:GetAttribute("StoryNote")).toBe("stove")
	end)

	it("thanks the owner who got out of the glowing Kettu, once, and no guest", function()
		local owner, ownersCards = newReader(OWNER.UserId)
		local guest, guestsCards = newReader(GUEST.UserId)

		FarmServerService.LeftGlowingKettu:Fire(FARM, guest)
		expect(story.thanked).toBeNil()
		FarmServerService.LeftGlowingKettu:Fire(FARM, owner)
		FarmServerService.LeftGlowingKettu:Fire(FARM, owner)

		expect(guestsCards).toEqual({})
		expect(ownersCards).toEqual({ ThankYou.idFor(true, true) })
		expect(story.thanked).toBe(true)
	end)

	it("doesn't say that the farm is saved while saving fails", function()
		local saves: any = require(
			"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
		)
		local owner, cards = newReader(OWNER.UserId)

		saves.SavingFailed:Fire(owner, true)
		FarmServerService.LeftGlowingKettu:Fire(FARM, owner)
		expect(cards).toEqual({ ThankYou.idFor(false, true) })

		-- The next visit comes from the last good save, so the card is new again.
		story.thanked = nil
		saves.FarmClosed:Fire(FARM)
		FarmServerService.LeftGlowingKettu:Fire(FARM, owner)
		expect(cards[2]).toBe(ThankYou.idFor(true, true))
	end)

	it("doesn't call the engine the next thing once no goal is left", function()
		local owner, cards = newReader(OWNER.UserId)
		story.note = "supper"

		FarmServerService.LeftGlowingKettu:Fire(FARM, owner)

		expect(cards).toEqual({ ThankYou.idFor(true, false) })
	end)

	it("hears of the letters, also from a guest", function()
		JobServerService.Paid:Fire(GUEST, "another job", 80)
		expect(story.facts.letters).toBeNil()
		JobServerService.Paid:Fire(GUEST, "starter", 80)
		expect(story.facts.letters).toBe(true)
	end)

	it("counts what the owner and a guest buy for the owner's farm", function()
		ShopServerService.Bought:Fire(GUEST, "mirja", "oilpump")
		ShopServerService.Bought:Fire(OWNER, "mirja", "headgasket")

		expect(story.facts.bought_oilpump).toBe(true)
		expect(story.facts.bought_headgasket).toBe(true)
	end)

	it("counts what a guest does for their own farm once the owner has gone", function()
		local own = NoteRules.new()
		StoryServerService:SetReader(function(farmId: string): NoteRules.Story?
			return if farmId == FARM then story else own
		end)
		local saves = require(
			"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
		)
		saves.HasLeft = function(_, farmId: string): boolean
			return farmId == FARM
		end

		ShopServerService.Bought:Fire(GUEST, "mirja", "oilpump")
		JobServerService.Paid:Fire(GUEST, "starter", 80)

		expect(story.facts.bought_oilpump).toBeNil()
		expect(own.facts.bought_oilpump).toBe(true)
		expect(own.facts.letters).toBe(true)
	end)

	it("counts food from Mirja, but not a coffee", function()
		story.note = "shop"
		expect(StoryServerService:GetLine(FARM)).toBe("Food and battery 0 of 2")
		ShopServerService.Bought:Fire(OWNER, "mirja", "coffee_cup")
		expect(StoryServerService:GetLine(FARM)).toBe("Food and battery 0 of 2")
		ShopServerService.Bought:Fire(GUEST, "mirja", "rye_bread")
		expect(StoryServerService:GetLine(FARM)).toBe("Food and battery 1 of 2")
	end)

	it("hears of the driver's seat, once it is tight", function()
		PartServerService.SlotChanged:Fire(KETTU, "seat_d")
		expect(story.facts.seat_d).toBeNil()
		isTight = true
		PartServerService.SlotChanged:Fire(KETTU, "seat_d")
		expect(story.facts.seat_d).toBe(true)
	end)

	it("counts a battery only when it gives power, and not the broken one", function()
		isTight = true
		battery = { t = "battery_std", c = 0 }
		PartServerService.SlotChanged:Fire(KETTU, "battery")
		expect(story.facts.battery).toBeNil()
		battery = { t = "battery_std", c = 100, x = { chg = 0 } }
		PartServerService.SlotChanged:Fire(KETTU, "battery")
		expect(story.facts.battery).toBeNil()
		battery = { t = "battery_std", c = 100 }
		PartServerService.SlotChanged:Fire(KETTU, "battery")
		expect(story.facts.battery).toBe(true)
	end)

	it("hears of the engine's parts on the stand", function()
		isTight = true
		PartServerService.SlotChanged:Fire(KETTU, "pistons")
		expect(story.facts.pistons).toBeNil()
		PartServerService.SlotChanged:Fire(STAND, "pistons")
		expect(story.facts.pistons).toBe(true)
		story.note = "engine"
		expect(StoryServerService:GetLine(FARM)).toBe("Engine 1 of 6")
	end)

	it("reads what is in the car when a farm comes from its save", function()
		FarmServerService:Remove(FARM)
		isTight = true
		battery = { t = "battery_std", c = 100 }
		addFarm()

		expect(story.facts.seat_d).toBe(true)
		expect(story.facts.battery).toBe(true)
		expect(story.facts.wheel_fl).toBe(true)
	end)

	it("asks a player who starves to eat first, before the lesson and the goal", function()
		local owner = newReader(OWNER.UserId)
		local bars = Needs.forNewPlayer()
		SurvivalServerService.GetBars = function()
			return bars
		end
		local function linesAt(hunger: number): { string? }
			bars.Hunger = hunger
			SurvivalServerService.HungerStageChanged:Fire(owner, Needs.hungerStage(bars))
			return { owner:GetAttribute("StoryLine"), owner:GetAttribute("StoryMore") }
		end

		expect(linesAt(20)).toEqual({ "Light the stove" })
		expect(linesAt(19)).toEqual({ "Eat something", "Light the stove" })
		story.note = "wheels"
		expect(linesAt(19)).toEqual({ "Eat something", "Wheels 0 of 4" })
		expect(linesAt(60)).toEqual({ "Step 1 of 3: Take a wheel from the barn wall" })
	end)

	it("gives a new player a second line, and one line again once they aren't new", function()
		local owner = newReader(OWNER.UserId)
		owner:SetAttribute("IsRookie", true)
		StoryServerService.Changed:Fire(FARM)
		local function look(): (string?, string?)
			SurvivalServerService.HungerStageChanged:Fire(owner, "Fed")
			return owner:GetAttribute("StoryLine"), owner:GetAttribute("StoryMore")
		end

		expect({ look() }).toEqual({ "Light the stove", "It is in the house" })
		story.note = "battery"
		expect({ look() }).toEqual({ "Battery and seat 0 of 2", "Home is Koivuranta" })
		owner:SetAttribute("IsRookie", false)
		expect({ look() }).toEqual({ "Battery and seat 0 of 2" })
	end)

	it("sends a new player to work who lacks the money, and counts the logs", function()
		local owner = newReader(OWNER.UserId)
		owner:SetAttribute("IsRookie", true)
		story.note = "parts"
		local cash: number?, brought: number?, nextWork: string? = 178, nil, nil
		EconomyServerService.GetCash = function()
			return cash
		end
		LogsServerService.GetBrought = function()
			return brought
		end
		LogsServerService.GetNextWork = function()
			return nextWork
		end
		local function more(): string?
			SurvivalServerService.HungerStageChanged:Fire(owner, "Fed")
			return owner:GetAttribute("StoryMore")
		end

		expect(more()).toBe("Earn 7 D at the board")
		brought = 0
		expect(more()).toBe("Bring 8 logs")
		brought, nextWork = nil, "07:00"
		expect(more()).toBe("New jobs come at 07:00")
		cash = 185
		expect(more()).toBe("At Mirja's shop, 185 D")
		-- Their save isn't open yet.
		cash = nil
		expect(more()).toBe("At Mirja's shop, 185 D")
	end)

	it("asks for the new battery in their hands first, and not for the broken one", function()
		local owner = newReader(OWNER.UserId)
		owner:SetAttribute("IsRookie", true)
		story.note = "parts"
		local bodies: any = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
		)
		local map: any = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
		)
		bodies.living = function(): any
			return { Position = Vector3.zero }
		end
		map.IsInVillage = function(): boolean
			return true
		end
		local condition = 100
		ItemServerService.GetCarried = function(): any
			return { Record = { t = "battery_std", c = condition } }
		end
		local function more(): string?
			SurvivalServerService.HungerStageChanged:Fire(owner, "Fed")
			return owner:GetAttribute("StoryMore")
		end

		expect(more()).toBe("Load the battery first")
		condition = 0
		expect(more()).toBe("At Mirja's shop, 185 D")
	end)

	it("asks a new player to eat their first bread, until they do", function()
		local owner = newReader(OWNER.UserId)
		owner:SetAttribute("IsRookie", true)
		story.note = "wheels"
		food = { { id = "rye_bread", left = 4 } }
		ItemServerService.Moved:Fire()
		SurvivalServerService.HungerStageChanged:Fire(owner, "Fed")
		expect(owner:GetAttribute("StoryLine")).toBe("Eat some bread")

		BackpackServerService.Ate:Fire(owner, "coffee_cup")
		expect(owner:GetAttribute("StoryLine")).toBe("Eat some bread")
		BackpackServerService.Ate:Fire(owner, "rye_bread")
		expect(owner:GetAttribute("StoryLine")).toBe("1 of 3: Take a wheel")
	end)

	it("asks nobody to eat who took a wheel first, or ate on another day", function()
		local owner, guest = newReader(OWNER.UserId), newReader(GUEST.UserId)
		story.note = "wheels"
		local function lineOf(player: any): string?
			player:SetAttribute("IsRookie", true)
			SurvivalServerService.HungerStageChanged:Fire(player, "Fed")
			return player:GetAttribute("StoryLine")
		end

		food = { { id = "rye_bread", left = 3 } }
		expect(lineOf(guest)).toBe("1 of 3: Take a wheel")

		food = { { id = "rye_bread", left = 4 } }
		expect(lineOf(owner)).toBe("Eat some bread")
		ItemServerService.GetCarried = function(): any
			return { Record = { t = "wheel_steel", c = 80 } }
		end
		expect(lineOf(owner)).toBe("2 of 3: Put it on")
		ItemServerService.GetCarried = function()
			return nil
		end
		expect(lineOf(owner)).toBe("1 of 3: Take a wheel")
	end)

	it("keeps the notes in their order after food and the battery are bought", function()
		story.note = "shop"
		ShopServerService.Bought:Fire(OWNER, "mirja", "meat_pie")
		ShopServerService.Bought:Fire(OWNER, "mirja", "battery_std")
		expect(StoryServerService:GetLine(FARM)).toBe("Deliver the letters")
		story.note = "battery"
		expect(StoryServerService:GetLine(FARM)).toBe("Battery and seat 0 of 2")
	end)
end)
