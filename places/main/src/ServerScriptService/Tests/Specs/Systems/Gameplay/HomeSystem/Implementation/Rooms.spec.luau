--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const Houses =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Houses")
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

	it("finds a house of the village that has a room, and no closed one", function()
		local village = Instance.new("Folder")
		local looks = { Size = Vector3.new(30, 11, 22), Rise = 9, Colour = Color3.new(1, 0, 0) }
		Houses.build(village, "Closed", looks, CFrame.new(100, 0, 0))
		local open = table.clone(looks) :: any
		open.DoorId = "spec-door"
		Houses.build(village, "Open", open, CFrame.new(200, 0, 0))
		expect(Rooms.isInsideOne(village, Vector3.new(200, 3.5, 0))).toBe(true)
		expect(Rooms.isInsideOne(village, Vector3.new(200, 3.5, -14))).toBe(false)
		expect(Rooms.isInsideOne(village, Vector3.new(100, 3.5, 0))).toBe(false)
	end)

	it("is near the stove within 6 studs of its front", function()
		local place = FarmLayout.Stove
		expect(Rooms.isNear(stove, at(place.X, 3, place.Z - 7), 7.5)).toBe(true)
		expect(Rooms.isNear(stove, at(place.X, 3, place.Z - 8), 7.5)).toBe(false)
		expect(Rooms.isNear(nil, at(place.X, 3, place.Z), 7.5)).toBe(false)
	end)
end)
