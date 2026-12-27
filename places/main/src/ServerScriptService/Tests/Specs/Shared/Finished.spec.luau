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
const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")

const PLACE = CFrame.new(100, 20, -50) * CFrame.Angles(0, math.rad(90), 0)

describe("Finished", function()
	local made: { Instance } = {}

	afterEach(function()
		for _, thing in made do
			thing:Destroy()
		end
		made = {}
	end)

	local function supply(names: { string })
		local models = FarmModels.build(names)
		models.Parent = ReplicatedStorage
		table.insert(made, models)
	end

	local function newParent(): Folder
		local parent = Instance.new("Folder")
		parent.Parent = workspace
		table.insert(made, parent)
		return parent
	end

	local function newBlock(parent: Instance, size: Vector3, at: CFrame): Part
		local block = Instance.new("Part")
		block.Anchored = true
		block.Size = size
		block.CFrame = at
		block.Parent = parent
		return block
	end

	local function meshOf(model: Model?, name: string): BasePart
		local mesh = if model then model:FindFirstChild(name) else nil
		assert(mesh and mesh:IsA("BasePart"), `there is no {name}`)
		return mesh
	end

	it("leaves the blocks alone while the file is not there", function()
		local parent = newParent()
		local block = newBlock(parent, Vector3.one, PLACE)

		local model = Finished.put({
			Name = "bed",
			At = PLACE,
			Parent = parent,
			Blocks = { block } :: { Instance },
		})

		expect(model).toBeNil()
		expect(#block:GetChildren()).toBe(0)
		expect(#parent:GetChildren()).toBe(1)
	end)

	it("has nothing to copy while the file is not there", function()
		expect(Finished.copier("bed")).toBeNil()
	end)

	it(
		"copies a model as often as somebody wants, each with its zero point in its place",
		function()
			supply({ "bed" })
			local parent = newParent()
			local one = Finished.put({ Name = "bed", At = PLACE, Parent = parent })
			assert(one, "there is no bed")

			local copy = Finished.copier("bed")
			assert(copy, "there is nothing to copy")
			local copies = newParent()
			copy(copies, PLACE)
			copy(copies, PLACE * CFrame.new(30, 0, 0))

			local count = 0
			for _, part in one:GetDescendants() do
				if part:IsA("BasePart") then
					count += 1
					local same = copies:FindFirstChild(part.Name)
					assert(same and same:IsA("BasePart"), `no {part.Name} was copied`)
					expect(same.CFrame:FuzzyEq(part.CFrame, 0.001)).toBe(true)
					expect(same.Anchored).toBe(true)
					expect(same.CanCollide).toBe(false)
					expect(same:FindFirstChildWhichIsA("Attachment")).toBeNil()
				end
			end
			expect(#copies:GetChildren()).toBe(2 * count)
		end
	)

	it("makes a copy bigger around its zero point, and keeps the next one as it was", function()
		supply({ "bed" })
		local copy = Finished.copier("bed")
		assert(copy, "there is nothing to copy")
		local scale = Vector3.new(2, 3, 4)
		local small = copy(newParent(), CFrame.identity)
		local big = copy(newParent(), CFrame.identity, scale)
		local again = copy(newParent(), CFrame.identity)

		for index, part in small do
			expect(big[index].Position:FuzzyEq(part.Position * scale, 0.001)).toBe(true)
			expect(big[index].ExtentsSize:FuzzyEq(part.ExtentsSize * scale, 0.001)).toBe(true)
			expect(again[index].Size:FuzzyEq(part.Size, 0.001)).toBe(true)
		end
	end)

	it("puts the zero point where it belongs, though Roblox turned the meshes", function()
		supply({ "bed" })
		local model = Finished.put({ Name = "bed", At = PLACE, Parent = newParent() })

		local blanket = meshOf(model, "Blanket")

		local wanted = PLACE * Vector3.new(0, 1.37, -1.1)
		expect((blanket.Position - wanted).Magnitude).toBeLessThan(0.001)
		expect(blanket.Anchored).toBe(true)
	end)

	it("gives wooden rooms a rough face, so that no lamp mirrors in them", function()
		local room, stove = Instance.new("Part"), Instance.new("Part")
		room.Name, stove.Name = "Inside", "Stove"
		table.insert(made, room)
		table.insert(made, stove)

		Finished.roughen(room)
		Finished.roughen(stove)

		expect(room.Material).toBe(Enum.Material.Fabric)
		expect(stove.Material).toBe(Enum.Material.Plastic)
	end)

	it("hides the blocks, and leaves them as hard as before", function()
		supply({ "bed" })
		local parent = newParent()
		local block = newBlock(parent, Vector3.new(3, 1, 7), PLACE)
		local words = Instance.new("SurfaceGui")
		words.Parent = block

		local model = Finished.put({
			Name = "bed",
			At = PLACE,
			Parent = parent,
			Blocks = { block } :: { Instance },
		})

		local mesh = block:FindFirstChildOfClass("SpecialMesh")
		expect(mesh and mesh.Scale).toEqual(Vector3.zero)
		expect(words.Enabled).toBe(false)
		expect(block.CanCollide and block.CanQuery).toBe(true)
		-- The camera behind a player stops only at what is not transparent.
		expect(block.Transparency).toBe(0)
		expect(meshOf(model, "Bed").CanCollide).toBe(false)
	end)

	it("moves with a door, and never holds it open", function()
		supply({ "house_door" })
		local size = Vector3.new(4.4, 7.4, 0.3)
		local leaf = newBlock(newParent(), size, PLACE * CFrame.new(2.2, 3.7, 0))
		local hinge = Instance.new("Attachment")
		hinge.Name = "Hinge"
		hinge.Position = Vector3.new(-2.2, 0, 0)
		hinge.Parent = leaf
		local model = Finished.put({
			Name = "house_door",
			At = PLACE,
			Parent = leaf,
			Blocks = { leaf } :: { Instance },
			On = leaf,
		})
		DoorLeaf.hang(leaf)
		local mesh = meshOf(model, "Leaf")
		local before = leaf.CFrame:ToObjectSpace(mesh.CFrame)

		expect(DoorLeaf.isBlocked(leaf)).toBe(false)
		DoorLeaf.turn(leaf, 90)

		local after = leaf.CFrame:ToObjectSpace(mesh.CFrame)
		expect((after.Position - before.Position).Magnitude).toBeLessThan(0.001)
		expect((mesh.Position - PLACE * Vector3.new(2.1833, 3.7, 0)).Magnitude).toBeGreaterThan(1)
	end)
end)
