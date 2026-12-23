--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const Rooms =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/Rooms")
const buildHouse = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildHouse"
)

-- A house as it stands on farm 1: turned, and far from the middle of the map
const PLACE = CFrame.new(300, 40, -900) * CFrame.Angles(0, math.rad(-90), 0)
const house = buildHouse.build(Instance.new("Folder"), PLACE)
const stove = house:FindFirstChild("Stove") :: Model

local function at(x: number, y: number, z: number): Vector3
	return (PLACE * CFrame.new(x, y, z)).Position
end

describe("Rooms", function()
	it("knows who stands in the house", function()
		expect(Rooms.isInside(house, at(0, 3, 0))).toBe(true)
		expect(Rooms.isInside(house, at(-18, 3, 13))).toBe(true)
	end)

	it("knows who doesn't: at the door, on the roof, or without a house", function()
		expect(Rooms.isInside(house, at(0, 3, -17))).toBe(false)
		expect(Rooms.isInside(house, at(0, 20, 0))).toBe(false)
		expect(Rooms.isInside(nil, at(0, 3, 0))).toBe(false)
	end)

	it("is beside the stove within 6 studs of its front", function()
		local place = FarmLayout.Stove
		expect(Rooms.isBeside(stove, at(place.X, 3, place.Z - 7))).toBe(true)
		expect(Rooms.isBeside(stove, at(place.X, 3, place.Z - 8))).toBe(false)
	end)
end)
