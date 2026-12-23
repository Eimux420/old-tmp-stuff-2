--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const Ground = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Ground"
)
const LandShape = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/LandShape"
) :: any
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const Rocks = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Rocks"
)

describe("the rocks and the far hills", function()
	it("aren't there while their models are missing", function()
		local map = Instance.new("Folder")
		Rocks.build(map)
		for _, thing in map:GetDescendants() do
			expect(thing:IsA("BasePart")).toBe(false)
		end
	end)

	it("stand on the ground beside the roads", function()
		for _, row in LandShape.rocks do
			local place = Vector2.new(row[2], row[4])
			expect(math.abs(row[3] - Ground.getHeight(place))).toBeLessThan(1)
			expect(Roads.find(place, 20)).toBeNil()
			expect(Rocks.covers(place)).toBe(true)
		end
	end)

	it("stop a car with the stone and not with the snow on it", function()
		local map = Instance.new("Folder")
		local takeAway = FinishedModels.put()
		Rocks.build(map)
		takeAway()
		local rocks = (map:FindFirstChild("Rocks") :: Instance):GetChildren()
		expect(#rocks).toBe(2 * #LandShape.rocks)
		for _, part in rocks :: { any } do
			expect(part.Anchored).toBe(true)
			expect(part.CanCollide).toBe(part.Name == "Rock")
		end
		local far = map:FindFirstChild("FarHills") :: Model
		expect(#far:GetChildren()).toBe(#LandShape.hills)
		expect(far.ModelStreamingMode).toBe(Enum.ModelStreamingMode.Persistent)
	end)
end)

describe("the hills", function()
	it("leave the land beside a road as it was, and rise behind it", function()
		local highest = 0
		for along = 800, 6500, 50 do
			local spot = Roads.at("Loop", along)
			local side = Vector2.new(-spot.Way.Y, spot.Way.X)
			for _, off in { -400, -300, -200, 200, 300, 400 } do
				highest = math.max(highest, Ground.getHeight(spot.Place + off * side))
			end
			for _, off in { -35, 35 } do
				local near = Ground.getHeight(spot.Place + off * side)
				expect(math.abs(near - Ground.getHeight(spot.Place))).toBeLessThan(3)
			end
		end
		expect(highest).toBeGreaterThan(50)
	end)
end)
