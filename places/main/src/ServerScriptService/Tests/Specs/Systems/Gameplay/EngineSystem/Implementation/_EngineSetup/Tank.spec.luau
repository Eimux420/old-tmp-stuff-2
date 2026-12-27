--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const FuelRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/FuelRules"
)
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const VehiclesDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/VehiclesDrawer"
)

type Saves = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
))
type Tank = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineSetup/Tank"
))

const FARM = "a"
const VAN = "a.2"

local saves: Saves
local Tank: Tank

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(userId: number): Player
	return {
		UserId = userId,
		Name = `Player{userId}`,
		Parent = game,
		Kick = function() end,
	} :: any
end

local function values(): { [string]: number }
	local vehicles = saves:FarmDrawer(FARM, VehiclesDrawer)
	assert(vehicles, "the farm is open")
	return vehicles[1].x
end

beforeEach(function()
	-- The save service remembers its farms.
	jest.resetModules()
	saves = require(
		"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
	)
	Tank = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineSetup/Tank"
	)
	saves:Use(FakeCloud.new():AddServer().Store, SaveSchema)
	saves:OpenAsync(newPlayer(10))
	local vehicles = saves:FarmDrawer(FARM, VehiclesDrawer)
	assert(vehicles, "the farm is open")
	table.insert(vehicles, { v = VAN, k = "van", x = { odo = 12 } })
end)

describe("Tank", function()
	it("gives a van from before there was petrol what a new one has", function()
		expect(Tank.read(VAN)).toBe(FuelRules.New)
	end)

	it("reads back what it wrote, and an empty tank too", function()
		Tank.write(VAN, 18.4)
		expect(Tank.read(VAN)).toBe(18.4)
		Tank.write(VAN, 0)
		expect(Tank.read(VAN)).toBe(0)
	end)

	it("writes short numbers, and leaves the van's other values", function()
		Tank.write(VAN, 18.40372915)

		expect(values()).toEqual({ odo = 12, fuel = 18.4 })
	end)

	it("knows no record for a van without a farm", function()
		Tank.write("van1", 3)

		expect(Tank.read("van1")).toBe(FuelRules.New)
		expect(values()).toEqual({ odo = 12 })
	end)
end)
