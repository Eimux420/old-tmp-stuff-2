--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)

type Homes = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/HomeServerService"
))

const ANNA = { Name = "Anna" } :: any
const FARM = "farm-a"

local homes: Homes
local moment = 0
local isHouseOpen = false
local lit: { string } = {}
local changes = 0

local function live(seconds: number)
	for _ = 1, seconds do
		homes:Update(1)
	end
end

local function house(farmId: string): any
	return homes:GetHouse(farmId)
end

local function open(farmId: string)
	homes:Open(farmId, {
		IsHouseOpen = function()
			return isHouseOpen
		end,
		IsBarnOpen = function()
			return false
		end,
	})
end

beforeEach(function()
	-- The service remembers its farms.
	jest.resetModules()
	homes = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/HomeServerService"
	)
	local clock: any = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
	)
	clock.GetAir = function()
		return -20
	end
	moment = ClockRules.nextTime(0, 20)
	clock.GetMoment = function()
		return moment
	end
	homes:Init()
	isHouseOpen, lit, changes = false, {}, 0
	homes.StoveLit:Connect(function(farmId: string)
		table.insert(lit, farmId)
	end)
	homes.Changed:Connect(function()
		changes += 1
	end)
	open(FARM)
end)

describe("HomeServerService", function()
	it("opens a cold house and a cold barn", function()
		expect(house(FARM)).toEqual({ Air = 8, Fire = 0, Logs = 10 })
		expect(homes:GetBarn(FARM)).toBe(-14)
	end)

	it("lights the stove with one log, and warms only that house", function()
		open("farm-b")
		expect(homes:AddLog(ANNA, FARM)).toBeNil()
		live(60)
		expect(house(FARM).Air).toBeGreaterThan(20)
		expect(house("farm-b").Air).toBeLessThan(8)
	end)

	it("says that the stove is lit once, and not for the next log", function()
		homes:AddLog(ANNA, FARM)
		homes:AddLog(ANNA, FARM)
		expect(lit).toEqual({ FARM })
	end)

	it("tells of a new log and of a fire that goes out, and not of the air", function()
		homes:AddLog(ANNA, FARM)
		expect(changes).toBe(1)
		live(100)
		expect(changes).toBe(1)
		live(30)
		expect(changes).toBe(2)
	end)

	it("says why a log doesn't go in", function()
		for _ = 1, 6 do
			homes:AddLog(ANNA, FARM)
		end
		expect(homes:AddLog(ANNA, FARM)).toBe("The stove is full.")
	end)

	it("cools faster with the door open", function()
		open("farm-b")
		live(60)
		local shut = house(FARM).Air
		isHouseOpen = true
		homes:Close(FARM)
		open(FARM)
		live(60)
		expect(house(FARM).Air).toBeLessThan(shut)
	end)

	it("fills the woodbox at six in the morning, once", function()
		homes:AddLog(ANNA, FARM)
		moment = ClockRules.nextTime(moment, 5)
		live(1)
		expect(house(FARM).Logs).toBe(9)

		moment = ClockRules.nextTime(moment, 6.1)
		live(1)
		expect(house(FARM).Logs).toBe(10)

		homes:AddLog(ANNA, FARM)
		live(1)
		expect(house(FARM).Logs).toBe(9)
	end)

	it("forgets a farm that is gone", function()
		homes:Close(FARM)
		live(1)
		expect(homes:GetHouse(FARM)).toBeNil()
		expect(homes:AddLog(ANNA, FARM)).toBeDefined()
	end)

	it("lets a night go by at once, for every farm", function()
		open("farm-b")
		homes:AddLog(ANNA, FARM)
		homes:AddLog(ANNA, FARM)
		changes = 0
		-- From 22:00 to 06:00, which are 300 seconds. The logs burn for 240.
		local airs = homes:PassTime(22, 30)
		expect(#airs[FARM]).toBe(300)
		expect(airs[FARM][240]).toBeGreaterThan(20)
		expect(airs[FARM][300]).toBeLessThan(airs[FARM][240])
		expect(airs["farm-b"][300]).toBeLessThan(8)
		expect(house(FARM)).toEqual({ Air = airs[FARM][300], Fire = 0, Logs = 8 })
		expect(changes).toBe(1)
	end)

	it("brings the new logs after a night that went by at once", function()
		homes:AddLog(ANNA, FARM)
		homes:PassTime(moment, moment + 10)
		expect(house(FARM).Logs).toBe(9)
		moment += 10
		live(1)
		expect(house(FARM).Logs).toBe(10)
	end)
end)
