--!strict

const CollectionService = game:GetService("CollectionService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)

-- Up in the air, away from everything the open place holds
const HEIGHT = 900
const ANNA, BEN = ThingId.farmOfPlayer(10), ThingId.farmOfPlayer(11)
const FARMS = { ANNA, BEN }

-- Each spec has services of its own, which start empty.
local builder: any
local doors: any
local farms: any
local homes: any
local items: any
local uses: any
local vehicles: any
local parent: Folder

local function doNothing() end

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(userId: number, place: Vector3?): Player
	local character = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.Position = place or Vector3.zero
	root.Parent = character
	character.PrimaryPart = root
	Instance.new("Humanoid").Parent = character
	character.Parent = parent
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = doNothing,
		Character = character,
		SetAttribute = doNothing,
		GetAttribute = doNothing,
	} :: any
end

-- The ids of all buttons on a farm
local function buttonsOf(farmId: string): { string }
	local ids: { string } = {}
	for _, thing in farms:GetFarm(farmId).Model:GetDescendants() do
		if thing:HasTag(UseSharedService.Tag) then
			table.insert(ids, thing:GetAttribute(UseSharedService.UseAttributes.Id))
		end
	end
	return ids
end

-- Somebody without a farm stands right at a button of a farm and presses it.
local function press(farmId: string, id: string)
	for _, thing in farms:GetFarm(farmId).Model:GetDescendants() do
		if thing:GetAttribute(UseSharedService.UseAttributes.Id) == id then
			local place = if thing:IsA("Attachment") then thing.WorldPosition else thing.Position
			uses:Interact(newPlayer(12, place), id)
			return
		end
	end
	error(`the farm {farmId} has no button {id}`)
end

-- The ids of everything in the world with this tag, by the farm it belongs to
local function countByFarm(tag: string, attribute: string): { [string]: number }
	local counts: { [string]: number } = {}
	for _, thing in CollectionService:GetTagged(tag) do
		local id = thing:GetAttribute(attribute)
		local farmId = if typeof(id) == "string" then ThingId.farmOf(id) else nil
		if farmId then
			counts[farmId] = (counts[farmId] or 0) + 1
		end
	end
	return counts
end

describe("Two farms on one server", function()
	beforeEach(function()
		jest.resetModules()
		local net: any = require(
			"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
		)
		net.Send = doNothing
		local saves = require(
			"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
		)
		builder = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/FarmBuilder"
		)
		doors = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorServerService"
		)
		farms = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
		)
		homes = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/HomeServerService"
		)
		items = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
		)
		uses = require(
			"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
		)
		vehicles = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
		)
		local setups: { any } = {
			require(
				"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/_VehicleSetup"
			),
			require(
				"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/_VehicleModels"
			),
			require(
				"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/_ItemSetup"
			),
			require(
				"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/_HomeSetup"
			),
		}
		for _, setup in setups do
			setup:Init()
		end
		parent = Instance.new("Folder")
		parent.Parent = workspace
		saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
		for number, farmId in FARMS do
			saves:OpenAsync(newPlayer(9 + number))
			local plot = table.clone(MapCatalog.Plots[number])
			plot.Height = HEIGHT
			builder.build(farmId, plot, parent, doNothing)
		end
	end)

	afterEach(function()
		for _, farmId in FARMS do
			builder.takeAway(farmId)
		end
		parent:Destroy()
	end)

	it("have buttons of their own", function()
		local seen: { [string]: boolean } = {}
		for _, farmId in FARMS do
			local ids = buttonsOf(farmId)
			-- The house, the barn, the stove and the Kettu's door at least
			expect(#ids).toBeGreaterThanOrEqual(4)
			for _, id in ids do
				expect(id).toEqual(expect.stringContaining(farmId))
				expect(seen[id]).toBeNil()
				seen[id] = true
			end
		end
	end)

	it("have things, places, boxes and cars that say whose they are", function()
		for _, farmId in FARMS do
			local list = items:List(farmId)
			expect(#list).toBeGreaterThan(0)
			for _, record in list do
				expect(ThingId.farmOf(record.u)).toBe(farmId)
				local place = Places.read(record.at)
				if place and place.Holder then
					expect(ThingId.farmOf(place.Holder)).toBe(farmId)
				end
			end
			local farm = farms:GetFarm(farmId)
			expect(ThingId.farmOf(farm.KettuId)).toBe(farmId)
			expect(ThingId.farmOf(farm.VanId)).toBe(farmId)
			expect(vehicles:Find(farm.VanId)).toBeDefined()
		end
		local boxes = countByFarm(ItemSharedService.BoxTag, ItemSharedService.BoxAttributes.Id)
		expect(boxes[ANNA]).toBeGreaterThan(0)
		expect(boxes[BEN]).toBe(boxes[ANNA])
	end)

	it("have a stove each, and one that is lit leaves the other house cold", function()
		-- The first look at the clock counts as a morning, which fills the woodboxes.
		homes:Update(0)
		press(ANNA, `{ANNA}:Stove`)
		homes:Update(60)

		local annas, bens = homes:GetHouse(ANNA), homes:GetHouse(BEN)
		expect(annas.Logs).toBe(bens.Logs - 1)
		expect(annas.Air).toBeGreaterThan(bens.Air)
	end)

	it("have doors of their own", function()
		local house = `{ANNA}:House`

		press(ANNA, house)

		expect(doors:IsOpen(house)).toBe(true)
		expect(doors:IsOpen(`{BEN}:House`)).toBe(false)
	end)

	it("are apart when one of them goes", function()
		local before = #items:List(BEN)
		local thingsBefore = countByFarm(ItemSharedService.Tag, "Uid")

		builder.takeAway(ANNA)

		local thingsAfter = countByFarm(ItemSharedService.Tag, "Uid")
		expect(thingsBefore[ANNA]).toBeGreaterThan(0)
		expect(thingsAfter[ANNA]).toBeNil()
		expect(thingsAfter[BEN]).toBe(thingsBefore[BEN])
		expect(#items:List(BEN)).toBe(before)
		expect(farms:Find(BEN, "Stove")).toBeDefined()
		expect(homes:GetHouse(ANNA)).toBeNil()
		expect(homes:GetHouse(BEN)).toBeDefined()
		expect(vehicles:Find(farms:GetFarm(BEN).VanId)).toBeDefined()
	end)
end)
