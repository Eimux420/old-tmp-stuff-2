--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Trees =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Trees")

const GROUND = 12

local function newTree(isBirch: boolean, isNear: boolean, x: number?): Trees.Tree
	return {
		Place = CFrame.new(x or 40, GROUND, -70) * CFrame.Angles(0, 2, 0),
		Height = 32,
		Width = 18,
		IsBirch = isBirch,
		IsNear = isNear,
	}
end

describe("Trees", function()
	local takeAway: (() -> ())?

	afterEach(function()
		if takeAway then
			takeAway()
			takeAway = nil
		end
	end)

	local function build(trees: { Trees.Tree }, season: "Winter" | "Summer"): { BasePart }
		local folder = Instance.new("Folder")
		return Trees.build(folder, "Forest", trees, season):GetChildren() :: any
	end

	it("stands there in plain shapes while one of the models is missing", function()
		takeAway = FinishedModels.put({ "spruce_a", "spruce_a_snow", "spruce_a_far_winter" })
		local parts = build({ newTree(false, true) }, "Winter")
		expect(#parts).toBe(3)
		for _, part in parts do
			expect(part:IsA("MeshPart") and (part :: MeshPart).TextureID ~= "").toBe(false)
		end
	end)

	it("needs two pieces for a near spruce and one for a far tree", function()
		takeAway = FinishedModels.put()
		expect(#build({ newTree(false, true) }, "Winter")).toBe(2)
		expect(#build({ newTree(false, false) }, "Winter")).toBe(1)
		expect(#build({ newTree(true, true) }, "Winter")).toBe(1)
		expect(#build({ newTree(true, true) }, "Summer")).toBe(2)
		expect(#build({ newTree(true, false) }, "Winter")).toBe(1)
	end)

	it("stands on the ground and is as high as the plain one", function()
		takeAway = FinishedModels.put()
		for _, isNear in { true, false } do
			local spruce = build({ newTree(false, isNear) }, "Winter")[1]
			expect(spruce.Position.Y - spruce.Size.Y / 2).toBeCloseTo(GROUND, 0)
			expect(spruce.Position.Y + spruce.Size.Y / 2).toBeCloseTo(GROUND + 36, 0)
			local birch = build({ newTree(true, isNear) }, "Winter")[1]
			expect(birch.Size.Y).toBeCloseTo(32 * 0.8, 0)
		end
	end)

	it("throws a shadow only when it is near, and its snow none", function()
		takeAway = FinishedModels.put()
		for _, part in build({ newTree(false, true) }, "Winter") do
			expect(part.CastShadow).toBe(part.Name ~= "Snow")
			expect(part.CanCollide or part.CanQuery or not part.Anchored).toBe(false)
		end
		expect(build({ newTree(false, false) }, "Winter")[1].CastShadow).toBe(false)
	end)

	it("takes a different spruce here and there, and the same one again", function()
		takeAway = FinishedModels.put()
		local sizes, count = {}, 0
		for x = 1, 12 do
			local size = tostring(build({ newTree(false, true, x) }, "Winter")[1].Size)
			expect(tostring(build({ newTree(false, true, x) }, "Winter")[1].Size)).toBe(size)
			if not sizes[size] then
				sizes[size] = true
				count += 1
			end
		end
		expect(count).toBe(3)
	end)

	it("is one model for the turn of the year", function()
		takeAway = FinishedModels.put()
		local folder = Instance.new("Folder")
		local model = Trees.build(folder, "Forest", { newTree(false, true) }, "Summer")
		expect(model:HasTag(SeasonSharedService.Tags.Summer.Far)).toBe(true)
		expect(model.Name).toBe("Forest")
	end)
end)
