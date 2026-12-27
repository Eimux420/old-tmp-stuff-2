--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterAll = JestGlobals.afterAll
const beforeAll = JestGlobals.beforeAll
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Directions =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Directions")
const FinishedBanks = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_FinishedBanks"
)
const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const Roadside = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Roadside"
)
const Woodpile = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Woodpile"
)
const Yards = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Yards"
)

local function flat(place: Vector3): Vector2
	return Vector2.new(place.X, place.Z)
end

describe("The model for a snow bank", function()
	it("is a straight one while the row goes on", function()
		expect(FinishedBanks.pick(1, true, true, 0.2)).toBe("snow_bank_a")
		expect(FinishedBanks.pick(1, true, true, 0.8)).toBe("snow_bank_b")
	end)

	it("runs out where the row ends, as somebody on the road sees it", function()
		-- On the right of the road, ahead is on the left of whoever looks at it.
		expect(FinishedBanks.pick(1, true, false, 0)).toBe("snow_bank_end_left")
		expect(FinishedBanks.pick(1, false, true, 0)).toBe("snow_bank_end_right")
		expect(FinishedBanks.pick(-1, true, false, 0)).toBe("snow_bank_end_right")
		expect(FinishedBanks.pick(-1, false, true, 0)).toBe("snow_bank_end_left")
	end)
end)

describe("The finished roadside", function()
	local map = Instance.new("Folder")

	beforeAll(function()
		local takeAway = FinishedModels.put()
		Roadside.build(map)
		Yards.build(map)
		takeAway()
	end)

	afterAll(function()
		map:Destroy()
	end)

	local function banks(): { BasePart }
		return (map:FindFirstChild("Snowbanks") :: Instance):GetChildren() :: any
	end

	it("has no plain shape left, and nothing that a car can hang on", function()
		for _, bank in banks() do
			expect(bank:IsA("MeshPart")).toBe(true)
			expect(bank.CanCollide or bank.CanQuery or bank.CastShadow).toBe(false)
		end
	end)

	it("lies beside the roads and never on one", function()
		for _, bank in banks() do
			expect(Roads.find(flat(bank.Position), 0)).toBeNil()
		end
	end)

	it("goes on along the loop road without a gap, except at the lanes and the woodpile", function()
		local loop = {}
		for _, bank in banks() do
			local spot = Roads.find(flat(bank.Position), 6)
			if spot and spot.Road == "Loop" then
				table.insert(loop, bank)
			end
		end
		for along = 760, Roads.getLength("Loop") - 60, 20 do
			local spot = Roads.at("Loop", along)
			for _, side in { -1, 1 } do
				local place = spot.Place
					+ side * spot.Piece.Width / 2 * Vector2.new(-spot.Way.Y, spot.Way.X)
				local nearest = math.huge
				for _, bank in loop do
					nearest = math.min(nearest, (flat(bank.Position) - place).Magnitude)
				end
				local isAtLane = false
				for _, plot in MapCatalog.Plots do
					local junction = Directions.getJunction(plot.Lane)
					isAtLane = isAtLane or math.abs(along - junction) < 40
				end
				local pile = MapCatalog.Woodpile
				local isAtPile = side == pile.Side and math.abs(along - pile.Along) < 30
				if not (isAtLane or isAtPile) then
					expect(nearest).toBeLessThan(14)
				end
			end
		end
	end)

	it("leaves the way to the woodpile open", function()
		for _, bank in banks() do
			expect(Woodpile.covers(flat(bank.Position))).toBe(false)
		end
	end)

	it("leaves the mouth of each lane open", function()
		for _, plot in MapCatalog.Plots do
			for along = 0, 60, 4 do
				local middle = Roads.at(plot.Lane, along).Place
				for _, bank in banks() do
					local nearest = bank.CFrame:PointToObjectSpace(
						Vector3.new(middle.X, bank.Position.Y, middle.Y)
					)
					local isIn = math.abs(nearest.X) < bank.Size.X / 2
						and math.abs(nearest.Z) < bank.Size.Z / 2
					expect(isIn).toBe(false)
				end
			end
		end
	end)

	it("has a finished fence that still stops a car", function()
		for _, plot in MapCatalog.Plots do
			local yard = map:FindFirstChild(plot.Id) :: Instance
			local fences, blocks = 0, 0
			for _, piece in yard:GetChildren() do
				if piece.Name == "Fence" then
					fences += 1
					expect((piece :: BasePart).CanCollide).toBe(false)
				elseif piece.Name == "FenceBlock" then
					blocks += 1
					expect((piece :: BasePart).CanCollide).toBe(true)
				end
			end
			expect(fences).toBeGreaterThan(20)
			expect(blocks).toBe(fences)
			expect(yard:FindFirstChild("Rail")).toBeNil()
		end
	end)
end)
