--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WarningView = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_WarningView"
)

-- Below Roblox's bar, which takes 58 of it
const SMALLEST, SMALL, LARGEST_PHONE = 320 - 58, 360 - 58, 440 - 58
const TABLET = 744 - 58

describe("hasRoomForBoth", function()
	it("should have one line in a car on the smallest phone", function()
		expect(WarningView.hasRoomForBoth("InCar", "Weather", SMALLEST)).toBe(false)
		expect(WarningView.hasRoomForBoth("InCar", "Weather", SMALL)).toBe(true)
	end)

	it("should have one line about hunger in a car on every phone", function()
		expect(WarningView.hasRoomForBoth("InCar", "Hunger", SMALLEST)).toBe(false)
		expect(WarningView.hasRoomForBoth("InCar", "Hunger", LARGEST_PHONE)).toBe(false)
		expect(WarningView.hasRoomForBoth("InCar", "Hunger", TABLET)).toBe(true)
	end)

	it("should have both lines there on foot and at work", function()
		expect(WarningView.hasRoomForBoth("OnFoot", "Hunger", SMALLEST)).toBe(true)
		expect(WarningView.hasRoomForBoth("AtWork", "Hunger", SMALLEST)).toBe(true)
	end)

	it("should never leave out a part of the news", function()
		expect(WarningView.hasRoomForBoth("InCar", "News", SMALLEST)).toBe(true)
	end)
end)
