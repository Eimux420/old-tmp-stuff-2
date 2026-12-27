--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Ground = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Ground"
)
const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const Woodpile = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Woodpile"
)

const map = Instance.new("Folder")
Woodpile.build(map)
const pile = map:FindFirstChild("Woodpile") :: Model
const heart = pile.PrimaryPart :: BasePart
const spot = Roads.at(MapCatalog.Woodpile.Road, MapCatalog.Woodpile.Along)
-- The two that people bump into
const blocks = { heart, pile:FindFirstChild("HeartTop") :: BasePart }

local function getLogs(): { BasePart }
	local logs: { BasePart } = {}
	for _, part in pile:GetChildren() do
		if part.Name == "Bark" then
			table.insert(logs, part :: BasePart)
		end
	end
	return logs
end

local function flat(place: Vector3): Vector2
	return Vector2.new(place.X, place.Z)
end

local function groundAt(place: Vector2): string?
	local _, slot = Ground.read(place)
	local ground = GroundCatalog.getBySlot(slot)
	return if ground then ground.Id else nil
end

describe("the woodpile", function()
	it("stands on the ground beside the road, and looks at it", function()
		expect(Roads.find(flat(heart.Position), 0)).toBeNil()
		local toRoad = spot.Place - flat(heart.Position)
		expect(heart.CFrame.LookVector:Dot(Vector3.new(toRoad.X, 0, toRoad.Y).Unit)).toBeCloseTo(1)
		local foot = heart.Position.Y - heart.Size.Y / 2
		for _, across in { -5, 0, 5 } do
			local place = heart.CFrame * Vector3.new(across, 0, 0)
			expect(math.abs(foot - Ground.getHeight(flat(place)))).toBeLessThan(0.4)
		end
	end)

	it("has trodden snow before it, where a van can stop", function()
		for _, across in { -14, 0, 14 } do
			for _, studs in { 4, 8, 12 } do
				local place = flat(heart.CFrame * Vector3.new(across, 0, -studs))
				if Roads.find(place, 0) == nil then
					expect(groundAt(place)).toBe("Lane")
				end
				expect(Woodpile.covers(place) or Roads.find(place, 0) ~= nil).toBe(true)
			end
		end
	end)

	it("stops people with two blocks, and not with every log", function()
		local logs = getLogs()
		expect(#logs).toBe(8 + 7 + 6 + 5 + 4)
		for _, log in logs do
			expect(log.CanCollide).toBe(false)
		end
		for _, block in blocks do
			expect(block.CanCollide).toBe(true)
		end
	end)

	it("hides the two blocks behind its logs", function()
		for _, block in blocks do
			local half = block.Size / 2
			local isUnderLog = false
			for _, log in getLogs() do
				local at = block.CFrame:PointToObjectSpace(log.Position)
				-- Every cut end stands out before the block.
				expect(log.Size.X / 2 - math.abs(at.Z)).toBeGreaterThan(half.Z)
				local thick = log.Size.Y / 2
				isUnderLog = isUnderLog or (at.X + thick > half.X and at.Y + thick > half.Y)
			end
			-- And its upper corners are not over the rows.
			expect(isUnderLog).toBe(true)
		end
	end)

	it("keeps its own side of the road free, and nothing else", function()
		local side = MapCatalog.Woodpile.Side * Vector2.new(-spot.Way.Y, spot.Way.X)
		expect(Woodpile.covers(flat(heart.Position))).toBe(true)
		expect(Woodpile.covers(spot.Place - 20 * side)).toBe(false)
		expect(Woodpile.covers(spot.Place + 20 * side + 40 * spot.Way)).toBe(false)
		expect(Woodpile.covers(spot.Place + 60 * side)).toBe(false)
	end)
end)
