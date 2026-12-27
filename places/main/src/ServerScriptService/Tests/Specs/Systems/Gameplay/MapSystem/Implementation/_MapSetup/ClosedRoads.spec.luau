--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ClosedRoads = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_ClosedRoads"
)
const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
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

	it("say so on both sides of their sign, the finished one too", function()
		local function getBacks(parent: Folder): { SurfaceGui }
			ClosedRoads.build(parent)
			local backs = {}
			for _, words in parent:GetDescendants() do
				if words:IsA("SurfaceGui") and words.Enabled then
					if words.Face == Enum.NormalId.Back then
						table.insert(backs, words)
					end
				end
			end
			return backs
		end
		local plain = Instance.new("Folder")
		expect(#getBacks(plain)).toBe(#MapCatalog.ClosedRoads)
		plain:Destroy()

		local takeAway = FinishedModels.put()
		-- In no world, a sign is there only as long as something holds on to its folder.
		local finished = Instance.new("Folder")
		local backs = getBacks(finished)
		takeAway()
		expect(#backs).toBe(#MapCatalog.ClosedRoads)
		for _, words in backs do
			expect((words:FindFirstChildOfClass("TextLabel") :: TextLabel).Text).toBe(
				"ROAD CLOSED\nSNOW"
			)
			local plate = words.Parent :: Part
			expect(plate.Transparency).toBe(1)
			expect(plate.CanCollide).toBe(false)
			-- Nothing of the finished sign stands in front of them.
			local model = (plate.Parent :: Instance):FindFirstChild("sign_closed", true)
			expect(model).never.toBeNil()
			for _, part in (model :: Instance):GetDescendants() do
				if part:IsA("BasePart") then
					local behind = plate.CFrame:PointToObjectSpace(part.Position).Z
						+ part.Size.Z / 2
					expect(behind).toBeLessThan(plate.Size.Z / 2)
				end
			end
		end
		finished:Destroy()
	end)
end)
