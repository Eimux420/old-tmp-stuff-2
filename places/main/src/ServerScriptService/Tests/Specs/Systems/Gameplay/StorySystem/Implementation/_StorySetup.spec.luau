--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const NoteRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteRules"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

const OWNER, GUEST = { UserId = 1 } :: any, { UserId = 2 } :: any
-- Whoever has the other plot, so that the guest is one
const NEIGHBOUR = { UserId = 3 } :: any
const FARM = ThingId.farmOfPlayer(1)
const KETTU = `{FARM}.2`
const STAND = `{FARM}.engine`

local story: NoteRules.Story
-- Each spec has services of its own, which start empty.
local FarmServerService: any
local ItemServerService: any
local JobServerService: any
local PartServerService: any
local ShopServerService: any
local StoryServerService: any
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

describe("The story's setup", function()
	beforeEach(function()
		jest.resetModules()
		FarmServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
		)
		ItemServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
		)
		JobServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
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
		local attributes: { [string]: any } = { StoryNote = "stove" }
		local seenAtOpening: { string } = {}
		local neighbour = {
			UserId = NEIGHBOUR.UserId,
			GetAttribute = function(_, name: string): any
				return attributes[name]
			end,
			SetAttribute = function(_, name: string, value: any)
				attributes[name] = value
				if name == "StoryReads" then
					table.insert(seenAtOpening, attributes.StoryPaper)
				end
			end,
		}

		read(neighbour)
		read(neighbour)

		expect(seenAtOpening).toEqual({ "shop", "shop" })
		expect(attributes.StoryReads).toBe(2)
		expect(attributes.StoryNote).toBe("stove")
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

	it("keeps the notes in their order after food and the battery are bought", function()
		story.note = "shop"
		ShopServerService.Bought:Fire(OWNER, "mirja", "meat_pie")
		ShopServerService.Bought:Fire(OWNER, "mirja", "battery_std")
		expect(StoryServerService:GetLine(FARM)).toBe("Deliver the letters")
		story.note = "battery"
		expect(StoryServerService:GetLine(FARM)).toBe("Battery and seat 0 of 2")
	end)
end)
