--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

local function above(place: Vector2): Vector3
	return Vector3.new(place.X, 20, place.Y)
end

local function getPlot(id: string): MapCatalog.Plot
	for _, plot in MapCatalog.Plots do
		if plot.Id == id then
			return plot
		end
	end
	error(`{id} is no plot`)
end

describe("the roads of the map", function()
	it("starts at the village and is as long as file 03 says", function()
		local length = Roads.getLength("Loop") - MapCatalog.VillageAlong

		expect(length).toBeGreaterThan(5900)
		expect(length).toBeLessThan(6600)
		expect(Roads.at("Loop", MapCatalog.VillageAlong).Place.X).toBeCloseTo(0, -1)
	end)

	it("gives each piece a name of its own and a ground that exists", function()
		local seen: { [string]: boolean } = {}
		for _, road in MapCatalog.Roads do
			for _, piece in road.Pieces do
				expect(seen[piece.Id]).toBeUndefined()
				seen[piece.Id] = true
				expect(GroundCatalog.getById(piece.Ground)).toBeDefined()
			end
		end
	end)

	it("tells the piece, the surface and the way at every place of a road", function()
		for _, road in MapCatalog.Roads do
			for along = 40, Roads.getLength(road.Id) - 20, 40 do
				local spot = Roads.at(road.Id, along)
				local here = MapSharedService:FindRoad(above(spot.Place))
				assert(here, `No road at {road.Id} {along}`)
				expect(here.Id).toBe(spot.Piece.Id)
				expect(GripCatalog.Surfaces[here.Surface]).toBeDefined()
				expect(here.Way.Magnitude).toBeCloseTo(1)
				expect(here.Way:Dot(Vector3.new(spot.Way.X, 0, spot.Way.Y))).toBeGreaterThan(0.95)
				expect(here.Off).toBeLessThan(1)
			end
		end
	end)

	it("changes from one piece to the next where the table says", function()
		expect(Roads.at("Loop", 100).Piece.Id).toBe("V1")
		expect(Roads.at("Loop", 690).Piece.Id).toBe("V1")
		expect(Roads.at("Loop", 710).Piece.Id).toBe("W1")
		expect(Roads.at("Loop", 5000).Piece.Id).toBe("W5")
		expect(Roads.at("Loop", 6300).Piece.Id).toBe("W7")
	end)

	it("ends at the edge of the road", function()
		local spot = Roads.at("Loop", 2000)
		local across = Vector2.new(-spot.Way.Y, spot.Way.X)

		expect(MapSharedService:FindRoad(above(spot.Place + 14 * across))).toBeDefined()
		expect(MapSharedService:FindRoad(above(spot.Place + 17 * across))).toBeUndefined()
		expect(MapSharedService:GetWay(above(spot.Place + 17 * across))).toBeUndefined()
		expect(MapSharedService:FindRoad(Vector3.zero)).toBeUndefined()
	end)
end)

describe("the village", function()
	it("is along its street, and neither on the way to it nor on a farm", function()
		const middle = MapCatalog.VillageAlong
		for _, along in { middle - 200, middle, middle + 200 } do
			expect(MapSharedService:IsInVillage(above(Roads.at("Loop", along).Place))).toBe(true)
		end
		expect(MapSharedService:IsInVillage(above(Roads.at("Loop", 1500).Place))).toBe(false)
		for _, plot in MapCatalog.Plots do
			expect(MapSharedService:IsInVillage(above(plot.Middle))).toBe(false)
		end
	end)
end)

describe("the plots of the map", function()
	it("lets the lane of each farm run from the loop road through its gate", function()
		for _, plot in MapCatalog.Plots do
			local start = Roads.at(plot.Lane, 0)
			local onLoop = MapSharedService:FindRoad(above(start.Place))
			expect(onLoop and string.sub(onLoop.Id, 1, 1)).toBe("W")
			local last = Roads.at(plot.Lane, Roads.getLength(plot.Lane)).Place

			expect(MapSharedService:FindPlot(above(last))).toBe(plot)
			expect(MapSharedService:FindPlot(above(start.Place))).toBeUndefined()
		end
	end)

	it("puts the farms where the drive from the village takes them", function()
		local first = Roads.find(Roads.at("F1", 0).Place)
		local second = Roads.find(Roads.at("F2", 0).Place)
		assert(first and second, "The lanes meet the loop road")

		-- File 03, section 2.4: 4,600 and 5,900 studs from the village
		expect(math.abs(first.Along - MapCatalog.VillageAlong - 4600)).toBeLessThan(30)
		expect(math.abs(second.Along - MapCatalog.VillageAlong - 5900)).toBeLessThan(30)
		expect(getPlot("Farm1").Name).toBe("Koivuranta")
	end)
end)
