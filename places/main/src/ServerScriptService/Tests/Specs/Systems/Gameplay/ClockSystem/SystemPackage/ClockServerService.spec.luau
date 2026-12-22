--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ClockServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
)
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)

local before: any = nil

describe("ClockServerService", function()
	beforeEach(function()
		before = workspace:GetAttribute("ClockZero")
		workspace:SetAttribute("ClockZero", nil)
	end)

	afterEach(function()
		workspace:SetAttribute("ClockZero", before)
	end)

	it("opens at 07:30 on a Monday", function()
		ClockServerService:Init()

		expect(ClockSharedService:Read()).toEqual({
			Day = 1,
			Weekday = "Monday",
			Hour = 7,
			Minute = 30,
		})
	end)

	it("goes on by itself", function()
		ClockServerService:Init()
		-- As if the server had opened 75 seconds ago
		workspace:SetAttribute("ClockZero", workspace:GetAttribute("ClockZero") :: number - 75)

		expect(ClockSharedService:GetHour()).toBeCloseTo(8.5)
	end)

	it("moves on to an hour later the same day", function()
		ClockServerService:Init()
		ClockServerService:MoveTo(16)

		expect(ClockSharedService:Read().Day).toBe(1)
		expect(ClockSharedService:GetHour()).toBeCloseTo(16)
	end)

	it("moves on to the next day for an hour that is over", function()
		ClockServerService:Init()
		ClockServerService:MoveTo(7)

		expect(ClockSharedService:Read()).toEqual({
			Day = 2,
			Weekday = "Tuesday",
			Hour = 7,
			Minute = 0,
		})
	end)

	it("knows the air and the lamps of its hour", function()
		ClockServerService:Init()
		ClockServerService:MoveTo(13)
		expect(ClockSharedService:GetAir()).toBeCloseTo(-7)
		expect(ClockSharedService:AreLampsOn()).toBe(false)

		ClockServerService:MoveTo(5)
		expect(ClockSharedService:GetAir()).toBeCloseTo(-15)
		expect(ClockSharedService:AreLampsOn()).toBe(true)
	end)
end)
