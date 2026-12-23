--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Ice =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Ice")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const findRoadPlace = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/findRoadPlace"
)

-- Far above the map, so nothing else is in the way
const HEIGHT = 1500
const ROAD = "F1"

local folder: Folder
local car: Model
local spot: Roads.Spot
local side: Vector2

local function toWorld(place: Vector2): Vector3
	return Vector3.new(place.X, HEIGHT, place.Y)
end

local function addBlock(name: string, middle: Vector3, size: Vector3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = middle
	part.Parent = folder
	return part
end

-- Puts the car so many studs beside the edge of the road.
local function putBeside(studs: number)
	local place = spot.Place + (spot.Piece.Width / 2 + studs) * side
	car:PivotTo(CFrame.new(toWorld(place)) * CFrame.Angles(0, 0, 1))
end

describe("findRoadPlace", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		folder.Parent = workspace
		spot = Roads.at(ROAD, Roads.getLength(ROAD) / 2)
		side = Vector2.new(-spot.Way.Y, spot.Way.X)
		addBlock("Ground", toWorld(spot.Place) - Vector3.new(0, 1, 0), Vector3.new(300, 2, 300))
		car = Instance.new("Model")
		local block = Instance.new("Part")
		block.Anchored = true
		block.Size = Vector3.new(6, 3, 14)
		block.Parent = car
		car.PrimaryPart = block
		car.Parent = folder
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it("sets a car from the ditch on the road, along it", function()
		putBeside(12)
		local place = findRoadPlace(car)
		assert(place, "There is a road")
		local onRoad = Roads.find(Vector2.new(place.X, place.Z))
		expect(onRoad).never.toBeNil()
		expect(place.Y).toBeCloseTo(HEIGHT, 1)
		expect(place.UpVector.Y).toBeCloseTo(1, 3)
		local way = Vector2.new(place.LookVector.X, place.LookVector.Z)
		expect(math.abs(way:Dot(spot.Way))).toBeGreaterThan(0.95)
	end)

	it("knows no road for a car that is on one, or too far from all", function()
		car:PivotTo(CFrame.new(toWorld(spot.Place)))
		expect(findRoadPlace(car)).toBeNil()
		putBeside(40)
		expect(findRoadPlace(car)).toBeNil()
	end)

	it("never takes a car across ice", function()
		putBeside(20)
		local between = spot.Place + (spot.Piece.Width / 2 + 10) * side
		local sheet = addBlock("Ice", toWorld(between), Vector3.new(12, 1, 12))
		sheet:AddTag(Ice.Tag)
		expect(findRoadPlace(car)).toBeNil()
	end)

	it("finds a place beside something that stands on the road", function()
		putBeside(12)
		local first = findRoadPlace(car)
		assert(first, "There is a road")
		addBlock("Rock", first.Position + Vector3.new(0, 3, 0), Vector3.new(6, 6, 6))
		local second = findRoadPlace(car)
		assert(second, "There is room further on")
		expect((second.Position - first.Position).Magnitude).toBeGreaterThan(10)
	end)
end)
