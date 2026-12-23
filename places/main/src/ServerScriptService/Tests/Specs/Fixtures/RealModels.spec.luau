--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

-- Studs
const NEAR = 0.01

-- tools/ci/run-specs-task.luau puts the real files aside, so that the other
-- specs see the game without them or with their stand-ins.
const real = ServerStorage:FindFirstChild("Models") or ReplicatedStorage:FindFirstChild("Models")

type Things = { [string]: { At: Vector3, Size: Vector3? } }

local function find(name: string): Model?
	local model = if real then real:FindFirstChild(name) else nil
	return if model and model:IsA("Model") then model else nil
end

-- Every mesh and every point of a model, seen from its zero point
local function thingsIn(model: Model): Things
	local mount = model:FindFirstChild("Mount", true) :: Attachment
	local zero = (mount.Parent :: BasePart).CFrame * mount.CFrame
	local things: Things = {}
	for _, thing in model:GetDescendants() do
		if thing:IsA("BasePart") then
			things[thing.Name] = { At = zero:PointToObjectSpace(thing.Position), Size = thing.Size }
		elseif thing:IsA("Attachment") then
			local at = (thing.Parent :: BasePart).CFrame * thing.CFrame
			things[thing.Name] = { At = zero:PointToObjectSpace(at.Position) }
		end
	end
	return things
end

local function compare(name: string, standIn: Model, wrong: { string })
	local model = find(name)
	if model == nil then
		table.insert(wrong, `{name} is missing`)
		return
	end
	local wanted, given = thingsIn(standIn), thingsIn(model)
	for thing, want in wanted do
		local have = given[thing]
		if have == nil then
			table.insert(wrong, `{name} has no {thing}`)
		elseif not have.At:FuzzyEq(want.At, NEAR) then
			table.insert(wrong, `{name}, {thing} is at {have.At} and not at {want.At}`)
		elseif want.Size and not (have.Size :: Vector3):FuzzyEq(want.Size, NEAR) then
			table.insert(wrong, `{name}, {thing} is {have.Size} big and not {want.Size}`)
		end
	end
end

describe("the real files of the finished models", function()
	it("are the ones the stand-ins were made for", function()
		local wrong: { string } = {}
		for _, name in FinishedModels.names() do
			local standIn = FinishedModels.build(name)
			compare(name, standIn, wrong)
			standIn:Destroy()
		end
		local farm = FarmModels.build()
		for _, standIn in farm:GetChildren() do
			compare(standIn.Name, standIn :: Model, wrong)
		end
		farm:Destroy()

		expect(wrong).toEqual({})
	end)

	it("have as many bolts as the game's list gives each part", function()
		local wrong: { string } = {}
		for slotId, slot in FinishedModels.slots() do
			local known = Parts.Slots[slotId]
			local partType = if known then known.Factory else nil
			local model = find(slot.model :: string)
			local count = 0
			for _, thing in (if model then model:GetDescendants() else {}) :: { Instance } do
				if thing:IsA("Attachment") and string.find(thing.Name, "^Bolt%d+$") then
					count += 1
				end
			end
			if partType and count ~= FitRules.boltCount(partType) then
				table.insert(wrong, `{slotId} has {count} bolts`)
			end
		end

		expect(wrong).toEqual({})
	end)
end)
