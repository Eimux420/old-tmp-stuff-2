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

	it("knows no other road for a car that is on one", function()
		car:PivotTo(CFrame.new(toWorld(spot.Place)))
		expect(findRoadPlace(car)).toBeNil()
	end)

	it("brings a car from deep in the forest to the nearest road", function()
		for _, studs in { 30, 60, 120 } do
			putBeside(studs)
			local place = findRoadPlace(car)
			assert(place, `There is a road {studs} studs away`)
			local onRoad = Roads.find(Vector2.new(place.X, place.Z))
			assert(onRoad, "It stands on the road")
			expect(onRoad.Road).toBe(ROAD)
			expect((onRoad.Place - spot.Place).Magnitude).toBeLessThan(40)
			expect(place.Y).toBeCloseTo(HEIGHT, 1)
		end
	end)

	it("brings a car down from a hill to a road far below it", function()
		putBeside(100)
		car:PivotTo(car:GetPivot() + Vector3.new(0, 90, 0))
		local place = findRoadPlace(car)
		assert(place, "There is a road below the hill")
		expect(place.Y).toBeCloseTo(HEIGHT, 1)
	end)

	it("never takes a car across ice", function()
		putBeside(20)
		local between = spot.Place + (spot.Piece.Width / 2 + 10) * side
		-- A long lake beside the road, so there is no way around it either
		local sheet = addBlock("Ice", toWorld(between), Vector3.new(12, 1, 500))
		sheet.CFrame = CFrame.lookAlong(sheet.Position, Vector3.new(spot.Way.X, 0, spot.Way.Y))
		sheet:AddTag(Ice.Tag)
		expect(findRoadPlace(car)).toBeNil()

		putBeside(80)
		sheet.Size = Vector3.new(60, 1, 500)
		expect(findRoadPlace(car)).toBeNil()
	end)

	it("goes around a pond to another place on the road", function()
		putBeside(80)
		local between = spot.Place + (spot.Piece.Width / 2 + 30) * side
		local pond = addBlock("Ice", toWorld(between), Vector3.new(40, 1, 40))
		pond:AddTag(Ice.Tag)
		local place = findRoadPlace(car)
		assert(place, "The road goes on beside the pond")
		expect(Roads.find(Vector2.new(place.X, place.Z))).never.toBeNil()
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
