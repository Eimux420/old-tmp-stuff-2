--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DoorLeaf =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorLeaf")
const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const buildBarn = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildBarn"
)
const buildHouse = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildHouse"
)
const buildLeaf = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/buildLeaf"
)

const PLACE = CFrame.new(300, 12, 80) * CFrame.Angles(0, math.rad(-90), 0)

type Row = {
	Leaf: buildHouse.Leaf,
	-- Two corners of its wood in the finished model, seen from the foot of its hinge:
	-- the lower one beside the hinge, and the upper one across from it. The mesh of
	-- the house door is wider, because its hinges stick out.
	Low: Vector3,
	High: Vector3,
}

const HOUSE: Row = {
	Leaf = buildHouse.Leaf,
	Low = Vector3.new(0.02, 0.02, 0),
	High = Vector3.new(4.38, 7.38, 0),
}
const ROWS: { Row } = {
	HOUSE,
	{
		Leaf = buildBarn.Leaves[1],
		Low = Vector3.zero,
		High = Vector3.new(10.97, 12.3, 0),
	},
	{
		Leaf = buildBarn.Leaves[2],
		Low = Vector3.zero,
		High = Vector3.new(-10.97, 12.3, 0),
	},
}

describe("The leaf of a farm's door", function()
	local made: { Instance } = {}

	afterEach(function()
		for _, thing in made do
			thing:Destroy()
		end
		made = {}
	end)

	-- The leaf, and the mesh of its finished model before and after it was hung
	local function hang(leaf: buildHouse.Leaf): (BasePart, BasePart, BasePart)
		local models = FarmModels.build({ leaf.Finished })
		models.Parent = ReplicatedStorage
		local parent = Instance.new("Folder")
		parent.Parent = workspace
		table.insert(made, models)
		table.insert(made, parent)
		local part = buildLeaf(parent, PLACE, leaf, Color3.new())
		local model = part:FindFirstChild(leaf.Finished) :: Model
		local plain = models:FindFirstChild(leaf.Finished) :: Model
		return part, plain.PrimaryPart :: BasePart, model:FindFirstChild("Leaf") :: BasePart
	end

	for _, row in ROWS do
		it(`leaves no slit beside a shut {row.Leaf.Finished}`, function()
			local leaf = row.Leaf
			local _, before, after = hang(leaf)
			local foot = PLACE * CFrame.new(leaf.Foot)
			local toMiddle = if leaf.Foot.X < 0 then 1 else -1
			-- How far a corner of the wood is now from the hinge, and from its foot
			local function measure(corner: Vector3): (number, number)
				local part = before.CFrame:PointToObjectSpace(corner) / before.Size
				local now = foot:PointToObjectSpace(after.CFrame * (part * after.Size))
				return now.X * toMiddle, now.Y
			end

			local lowX, lowY = measure(row.Low)
			local highX, highY = measure(row.High)

			expect(lowX).toBeLessThan(0)
			expect(lowY).toBeLessThan(0)
			expect(highX).toBeGreaterThan(leaf.Size.X)
			expect(highY).toBeGreaterThan(leaf.Size.Y)
			-- A hair, or the wood would come out on the other side of a frame
			expect(math.max(-lowX, -lowY)).toBeLessThan(0.05)
			expect(math.max(highX - leaf.Size.X, highY - leaf.Size.Y)).toBeLessThan(0.05)
			expect(after.Size.Z).toBeCloseTo(before.Size.Z, 4)
		end)
	end

	it("stands where its block is, and turns with it", function()
		local leaf = HOUSE.Leaf
		local part, _, mesh = hang(leaf)
		local middle = leaf.Foot + Vector3.new(leaf.Size.X / 2, leaf.Size.Y / 2, 0)
		expect((part.Position - PLACE * middle).Magnitude).toBeLessThan(0.001)
		local shut = part.CFrame:ToObjectSpace(mesh.CFrame)

		DoorLeaf.hang(part)
		DoorLeaf.turn(part, 90)

		local open = part.CFrame:ToObjectSpace(mesh.CFrame)
		expect((open.Position - shut.Position).Magnitude).toBeLessThan(0.001)
		expect((part.Position - PLACE * middle).Magnitude).toBeGreaterThan(2)
	end)
end)
