--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ClosedRoads = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_ClosedRoads"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

describe("the closed side roads", function()
	it("keep trees out of the gap, and only there", function()
		for _, closed in MapCatalog.ClosedRoads do
			local spot = Roads.at(closed.Road, closed.Along)
			local out = closed.Side * Vector2.new(-spot.Way.Y, spot.Way.X)
			expect(ClosedRoads.covers(spot.Place + 60 * out)).toBe(true)
			expect(ClosedRoads.covers(spot.Place + 60 * out + 40 * spot.Way)).toBe(false)
			expect(ClosedRoads.covers(spot.Place + 250 * out)).toBe(false)
			expect(ClosedRoads.covers(spot.Place - 60 * out)).toBe(false)
		end
	end)

	it("leave every road free to drive on", function()
		local parent = Instance.new("Folder")
		ClosedRoads.build(parent)
		local count = 0
		for _, part in parent:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide then
				count += 1
				local reach = math.max(part.Size.X, part.Size.Y, part.Size.Z) / 2
				for _, side in { -1, 0, 1 } do
					local point = part.CFrame * (side * reach * Vector3.xAxis)
					expect(Roads.find(Vector2.new(point.X, point.Z), 2)).toBeNil()
				end
			end
		end
		expect(count).toBeGreaterThan(0)
		parent:Destroy()
	end)
end)
