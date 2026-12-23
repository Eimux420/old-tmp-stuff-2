--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const buildEngine = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildEngine"
)

-- What lies in the box MOTOR and what Mirja sells, in an order that works
const ORDER = {
	{ Type = "pistons_1300", Slot = "pistons" },
	{ Type = "cam_stock", Slot = "cam" },
	{ Type = "oilpump", Slot = "oilpump" },
	{ Type = "oilpan", Slot = "oilpan" },
	{ Type = "headgasket", Slot = "gasket" },
	{ Type = "head_1300", Slot = "head" },
}

describe("buildEngine", function()
	it("has a place for every part, and each fits when its turn comes", function()
		local folder = Instance.new("Folder")
		local stand = buildEngine.build(folder, CFrame.identity)
		local filled: { [string]: boolean? } = { block = true }
		local answers, wanted = {}, {}
		local bolts = 0
		for _, part in ORDER do
			local hasPlace = (stand.PrimaryPart :: BasePart):FindFirstChild(part.Slot) ~= nil
			local answer = FitRules.check(part.Type, part.Slot, function(slotId: string): boolean
				return filled[slotId] == true
			end)
			table.insert(answers, if hasPlace then `{part.Slot}: {answer}` else "no place")
			table.insert(wanted, `{part.Slot}: Fits`)
			filled[part.Slot] = true
			bolts += FitRules.boltCount(part.Type)
		end

		expect(answers).toEqual(wanted)
		expect(bolts).toBe(30)
		folder:Destroy()
	end)

	it("puts the head on top of the block and the pan under it", function()
		local folder = Instance.new("Folder")
		local block = buildEngine.build(folder, CFrame.identity).PrimaryPart :: BasePart
		local fitted: { Model } = {}
		for _, part in ORDER do
			local model = ItemModels.build(part.Type)
			local root = model.PrimaryPart :: BasePart
			local mount = root:FindFirstChild("Mount") :: Attachment
			local slot = block:FindFirstChild(part.Slot) :: Attachment
			model:PivotTo(slot.WorldCFrame * mount.WorldCFrame:Inverse() * model:GetPivot())
			table.insert(fitted, model)
		end
		local middle = block.Position.Y
		local head = (fitted[6].PrimaryPart :: BasePart).Position.Y
		local pan = (fitted[4].PrimaryPart :: BasePart).Position.Y

		expect(head > middle).toBe(true)
		expect(pan < middle).toBe(true)
		for _, model in fitted do
			model:Destroy()
		end
		folder:Destroy()
	end)
end)
