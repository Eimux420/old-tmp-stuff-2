--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const buildBarn = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildBarn"
)
const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)

local function isInside(point: Vector3, size: Vector2, room: number): boolean
	return math.abs(point.X) <= size.X / 2 - room and math.abs(point.Z) <= size.Y / 2 - room
end

describe("FarmLayout", function()
	it("looks in through the gate on every plot", function()
		for _, plot in MapSharedService:GetPlots() do
			local frame = FarmLayout.getFrame(plot)
			-- The lane runs from the gate to the yard, and ends before its middle.
			local gate = frame:PointToWorldSpace(Vector3.new(0, 0, 140))
			local road = MapSharedService:FindRoad(gate)
			expect(road and road.Id).toBe(plot.Lane)
			expect(frame.Position.Y).toBe(plot.Height)
			expect(MapSharedService:FindPlot(gate)).toBe(plot)
		end
	end)

	it("has the van and the start on the lane, and room between them", function()
		local plot = MapSharedService:GetPlots()[1]
		local frame = FarmLayout.getFrame(plot)
		for _, place in { FarmLayout.Van, FarmLayout.Spawn } do
			expect(MapSharedService:GetWay((frame * place).Position)).never.toBeNil()
		end
		local apart = (FarmLayout.Van.Position - FarmLayout.Spawn.Position).Magnitude
		expect(apart).toBeGreaterThan(12)
	end)

	it("keeps the way from the gate to the barn door free", function()
		-- The front corner of the house, on the side of the way
		local half = FarmLayout.HouseSize / 2
		for _, x in { -half.X, half.X } do
			local corner = FarmLayout.House:PointToWorldSpace(Vector3.new(x, 0, -half.Y))
			expect(corner.X).toBeLessThan(-20)
		end
		expect(FarmLayout.Barn.X).toBe(0)
		expect(FarmLayout.Barn.LookVector.Z).toBeCloseTo(1)
	end)

	it("brings things back beside the barn door, and never into its way", function()
		local row = (FarmLayout.ReturnRow - 1) * FarmLayout.ReturnGap
		for _, x in { 0, row } do
			local inBarn = FarmLayout.Barn:PointToObjectSpace(
				FarmLayout.Return.Position + Vector3.new(x, 0, 0)
			)
			-- In front of the barn, close to its wall, and not farther than its corner
			expect(-inBarn.Z).toBeGreaterThan(FarmLayout.BarnSize.Y / 2 + 2)
			expect(-inBarn.Z).toBeLessThan(FarmLayout.BarnSize.Y / 2 + 8)
			expect(math.abs(inBarn.X)).toBeLessThan(FarmLayout.BarnSize.X / 2)
			for _, leaf in buildBarn.Leaves do
				expect(math.abs(inBarn.X)).toBeGreaterThan(math.abs(leaf.Foot.X) + 2)
			end
		end
	end)

	it("has both buildings in the yard, on every plot", function()
		for _, plot in MapSharedService:GetPlots() do
			local yard = FarmLayout.getYard(plot)
			for _, building in
				{
					{ Frame = FarmLayout.House, Size = FarmLayout.HouseSize },
					{ Frame = FarmLayout.Barn, Size = FarmLayout.BarnSize },
				}
			do
				for _, x in { -0.5, 0.5 } do
					for _, z in { -0.5, 0.5 } do
						local corner = building.Frame:PointToWorldSpace(
							Vector3.new(x * building.Size.X, 0, z * building.Size.Y)
						)
						expect(isInside(corner, yard.Size, 0)).toBe(true)
					end
				end
			end
		end
	end)

	it("keeps everything inside its building", function()
		local inBarn = {
			FarmLayout.Kettu,
			FarmLayout.EngineStand,
			FarmLayout.WorkLamp,
			FarmLayout.Battery,
		}
		for _, wheel in FarmLayout.Wheels do
			table.insert(inBarn, wheel)
		end
		for _, box in FarmLayout.Boxes do
			table.insert(inBarn, box.Place)
		end
		for _, place in inBarn do
			expect(isInside(place.Position, FarmLayout.BarnSize, 1.5)).toBe(true)
		end
		local inHouse = table.clone(FarmLayout.Beds)
		table.insert(inHouse, FarmLayout.Stove)
		table.insert(inHouse, FarmLayout.Woodbox)
		for _, place in inHouse do
			expect(isInside(place.Position, FarmLayout.HouseSize, 1.5)).toBe(true)
		end
	end)

	it("knows what is inside a solid piece of furniture, and what only lies on it", function()
		for _, piece in FarmLayout.Furniture do
			if piece.IsSolid then
				local foot = FarmLayout.House * piece.At
				local middle = foot * Vector3.new(0, piece.Size.Y / 2, 0)
				local above = foot * Vector3.new(0, piece.Size.Y + 0.5, 0)
				expect(FarmLayout.isInFurniture(middle)).toBe(true)
				expect(FarmLayout.isInFurniture(above)).toBe(false)
			end
		end
	end)

	it("keeps the lamp and the engine stand out of the way of the big door", function()
		for _, leaf in buildBarn.Leaves do
			for _, place in { FarmLayout.WorkLamp, FarmLayout.EngineStand } do
				local way = (place.Position - leaf.Foot) * Vector3.new(1, 0, 1)
				expect(way.Magnitude).toBeGreaterThan(leaf.Size.X + 1)
			end
		end
	end)
end)
