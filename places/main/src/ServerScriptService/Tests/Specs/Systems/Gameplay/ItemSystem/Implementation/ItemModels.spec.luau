--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

describe("ItemModels", function()
	it("has a model with a mount and every bolt for each part type", function()
		local wrong = {}
		for id in Parts.Types do
			local model = ItemModels.build(id)
			local root = model.PrimaryPart
			local points = 0
			for _, child in model:GetDescendants() do
				if child:IsA("Attachment") and string.match(child.Name, "^Bolt%d+$") then
					points += 1
				end
			end
			local hasMount = root ~= nil and root:FindFirstChild("Mount") ~= nil
			if not hasMount or points ~= FitRules.boltCount(id) then
				table.insert(wrong, id)
			end
			model:Destroy()
		end

		expect(wrong).toEqual({})
	end)

	it("lets a loose part lie on what is lowest of it", function()
		local sunk = {}
		for id in Parts.Types do
			local model = ItemModels.build(id)
			local lies = model:GetAttribute("Lies")
			local turn = if typeof(lies) == "CFrame" then lies.Rotation else CFrame.identity
			local lowest, lowestSolid = math.huge, math.huge
			for _, piece in model:GetDescendants() do
				if piece:IsA("BasePart") then
					local place, half = turn * piece.CFrame, piece.Size / 2
					local reach = math.abs(place.RightVector.Y) * half.X
						+ math.abs(place.UpVector.Y) * half.Y
						+ math.abs(place.LookVector.Y) * half.Z
					lowest = math.min(lowest, place.Y - reach)
					if piece.CanCollide then
						lowestSolid = math.min(lowestSolid, place.Y - reach)
					end
				end
			end
			if lowestSolid - lowest > 0.15 then
				table.insert(sunk, id)
			end
			model:Destroy()
		end

		expect(sunk).toEqual({})
	end)

	it("refuses a part type that does not exist", function()
		expect(function()
			ItemModels.build("flying_carpet")
		end).toThrow("there is no part type flying_carpet")
	end)
end)

describe("ItemModels with the finished models", function()
	local takeAway: () -> ()

	beforeEach(function()
		takeAway = FinishedModels.put()
	end)

	afterEach(function()
		takeAway()
	end)

	-- The plain ones are out of blocks and not of meshes.
	local function isFinished(model: Model): boolean
		return (model.PrimaryPart :: BasePart):IsA("MeshPart")
	end

	-- Where the middle of the main piece is, counted from a Mount on this place.
	local function mainAt(model: Model, slot: CFrame): Vector3
		local root = model.PrimaryPart :: BasePart
		local mount = root:FindFirstChild("Mount") :: Attachment
		return (slot * mount.CFrame:Inverse()).Position
	end

	it("puts every finished part of the Kettu where the model maker has it", function()
		local wrong = {}
		for slotId, slot in FinishedModels.slots() do
			local name = slot.model :: string
			local known = Parts.Slots[slotId]
			-- What the car did not leave the factory with has the name of its model.
			local partType = if known and known.Factory then known.Factory else name
			local at = CFrame.new(slot.at[1], slot.at[2], slot.at[3])
				* CFrame.Angles(0, math.rad(slot.turn), 0)
			local original = FinishedModels.build(name)
			local model = ItemModels.build(partType, slotId)
			-- The game turns the slot on the left round, for the plain corner.
			local gameSlot = if slotId == "corner_fl" then at * CFrame.Angles(0, math.pi, 0) else at
			if model.Name ~= name or not mainAt(model, gameSlot):FuzzyEq(mainAt(original, at)) then
				table.insert(wrong, slotId)
			end
			original:Destroy()
			model:Destroy()
		end

		expect(wrong).toEqual({})
	end)

	it("holds them in the hands where the model maker says", function()
		local wrong = {}
		for id in Parts.Types do
			local model = ItemModels.build(id)
			local original = if isFinished(model) then FinishedModels.build(model.Name) else nil
			if original then
				local hold = model:GetAttribute("Hold") :: CFrame
				model:PivotTo(hold)
				local root = model.PrimaryPart :: BasePart
				if not root.CFrame:FuzzyEq(original:GetAttribute("Hold") :: CFrame, 1e-3) then
					table.insert(wrong, id)
				end
				original:Destroy()
			end
			model:Destroy()
		end

		expect(wrong).toEqual({})
	end)

	it("takes a plain block for a finished model that lacks a bolt", function()
		const folder = game:GetService("ReplicatedStorage"):FindFirstChild("Models") :: Folder
		const wheel = folder:FindFirstChild("wheel_steel") :: Model
		const bolt = (wheel.PrimaryPart :: BasePart):FindFirstChild("Bolt4") :: Attachment
		bolt:Destroy()

		const model = ItemModels.build("wheel_steel")

		expect(isFinished(model)).toBe(false)
		expect((model.PrimaryPart :: BasePart):FindFirstChild("Bolt4")).never.toBeNil()
		model:Destroy()
	end)
end)
