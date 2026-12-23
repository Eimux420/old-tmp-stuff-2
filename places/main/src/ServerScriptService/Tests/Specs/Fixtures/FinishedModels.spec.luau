--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

local function countBolts(model: Model): number
	local count = 0
	for _, thing in model:GetDescendants() do
		if thing:IsA("Attachment") and string.match(thing.Name, "^Bolt%d+$") then
			count += 1
		end
	end
	return count
end

describe("the stand-ins for the finished models", function()
	it("have as many bolts as the game's list gives each part", function()
		local wrong = {}
		for slotId, slot in FinishedModels.slots() do
			local known = Parts.Slots[slotId]
			local partType = if known then known.Factory else nil
			local model = FinishedModels.build(slot.model :: string)
			if partType and countBolts(model) ~= FitRules.boltCount(partType) then
				table.insert(wrong, slotId)
			end
			model:Destroy()
		end

		expect(wrong).toEqual({})
	end)

	it("have a slot of the game for each place on the finished car", function()
		local unknown = {}
		for slotId in FinishedModels.slots() do
			if Parts.Slots[slotId] == nil then
				table.insert(unknown, slotId)
			end
		end

		expect(unknown).toEqual({})
	end)

	it("have their main piece turned half around, as Roblox turns every mesh", function()
		local wheel = FinishedModels.build("wheel_steel")
		local root = wheel.PrimaryPart :: BasePart
		local mount = root:FindFirstChild("Mount") :: Attachment

		expect(root.Name).toBe("Rim")
		expect(root.CFrame.LookVector:FuzzyEq(Vector3.zAxis)).toBe(true)
		expect((root.CFrame * mount.CFrame):FuzzyEq(CFrame.identity)).toBe(true)
		wheel:Destroy()
	end)

	it("stand where the game looks, until they are taken away again", function()
		local takeAway = FinishedModels.put({ "battery_std" })
		expect(Models:Has("battery_std")).toBe(true)
		expect(Models:Has("wheel_steel")).toBe(false)
		takeAway()

		expect(Models:Has("battery_std")).toBe(false)
		expect(ReplicatedStorage:FindFirstChild("Models")).toBeNil()
	end)
end)
