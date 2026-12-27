--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PartSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartSharedService"
)
const PartWorld = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_PartWorld"
)

const HERE = Vector3.new(4000, 900, 4000)

local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function addModel(tag: string, attributes: { [string]: unknown })
	local model, root = Instance.new("Model"), Instance.new("Part")
	root.Anchored = true
	root.Position = HERE
	root.Parent = model
	model.PrimaryPart = root
	for name, value in attributes do
		model:SetAttribute(name, value)
	end
	model:AddTag(tag)
	model.Parent = workspace
	table.insert(made, model)
end

local function addPart(slotId: string, isBroken: boolean?)
	addModel(PartSharedService.CarPartTag, {
		Uid = `a.{slotId}`,
		PartType = "wheel_steel",
		At = PartSharedService:AtSlot("a.kettu", slotId),
		Bolts = "8888",
		Broken = isBroken,
	})
end

describe("PartWorld.cars", function()
	it("knows which of its slots have a part, and which a broken one", function()
		addModel(PartSharedService.CarTag, { Uid = "a.kettu", BuiltIn = "axle" })
		addPart("wheel_fl", true)
		addPart("wheel_fr")

		local car = PartWorld.cars(PartWorld.carParts(HERE), HERE)[1]

		local read = {}
		for _, slotId in { "axle", "wheel_fl", "wheel_fr", "wheel_rl" } do
			table.insert(read, { car.IsFilled(slotId), car.HasBroken(slotId) })
		end
		expect(read).toEqual({
			{ true, false },
			{ true, true },
			{ true, false },
			{ false, false },
		})
	end)
end)
