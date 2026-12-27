--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GoalNote = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_GoalNote"
)
const Top = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_Top"
)

-- What Roblox's own buttons leave of the bar on a phone of 568 x 320, and of 844 x 390
const SMALLEST, LARGE = 401, 677
const PAGE = GoalNote.width(true, 1)

-- Where the bars end and where the money starts in a bar this wide
local function neighboursIn(bar: number): (number, number)
	const bars, money = Top.Places.Bars, Top.Places.Money
	return bars.Position.X.Offset + bars.Size.X.Offset,
		bar + money.Position.X.Offset - money.Size.X.Offset
end

describe("roomFor", function()
	it("should stay where it is on a phone that has room for everything", function()
		const left, width = Top.roomFor(PAGE, LARGE, true, true)
		expect(width).toBeGreaterThanOrEqual(PAGE)
		expect({ Top.roomFor(PAGE, LARGE, false, false) }).toEqual({ left, width })
	end)

	it("should hold a whole page on the smallest phone, in a seat and on foot", function()
		for _, isInSeat in { true, false } do
			const _, width = Top.roomFor(PAGE, SMALLEST, isInSeat, false)
			expect(width).toBeGreaterThanOrEqual(PAGE)
		end
	end)

	it("should stand at the left end there, off the buttons below the bar", function()
		const _, room = Top.roomFor(PAGE, SMALLEST, false, false)
		expect(room).toBe(PAGE)
		expect(GoalNote.middleIn(room, 1)).toBe(PAGE / 2)
	end)

	it("should end where something stands", function()
		const barsEnd, moneyStart = neighboursIn(SMALLEST)
		const left, width = Top.roomFor(PAGE, SMALLEST, true, true)
		expect(left).toBeGreaterThanOrEqual(barsEnd)
		expect(left + width).toBeLessThanOrEqual(moneyStart)
	end)

	it("should leave both lines readable beside the money at a counter", function()
		const _, width = Top.roomFor(PAGE, SMALLEST, false, true)
		expect(GoalNote.hasRoomForMore(GoalNote.scaleIn(width, true, 1))).toBe(true)
	end)
end)
