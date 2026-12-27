--!strict

const CollectionService = game:GetService("CollectionService")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const PartSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartSharedService"
)
const Places = require("@game/ServerScriptService/Modules/Shared/Places")

type Models = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
))
type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
))

-- Up in the air, away from everything the open place holds.
const CAR = CFrame.new(4000, 800, 5000)

local itemModels: Models
local service: Service
local takeAway: () -> ()
local made: { Instance } = {}

beforeEach(function()
	jest.useFakeTimers()
	jest.resetModules()
	takeAway = FinishedModels.put()
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/Implementation/_NetSetup"):Init()
	require(
		"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
	):Init()
	const items = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
	)
	itemModels = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
	)
	items:SetModels(itemModels.build)
	service = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
	)
	service:Init()
	table.insert(made, ReplicatedStorage:FindFirstChild("Remotes") :: Folder)
end)

afterEach(function()
	jest.useRealTimers()
	takeAway()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function addCar(uid: string, slots: { [string]: CFrame }): Part
	local model, root = Instance.new("Model"), Instance.new("Part")
	root.Anchored = true
	root.CFrame = CAR
	root.Parent = model
	model.PrimaryPart = root
	for slotId, place in slots do
		local point = Instance.new("Attachment")
		point.Name = slotId
		point.CFrame = place
		point.Parent = root
	end
	service:AddCar(uid, model, {})
	table.insert(made, model)
	return root
end

local function add(uid: string, partType: string, at: string, condition: number): Model
	local model = itemModels.build(partType)
	service:AddPart({ u = uid, t = partType, at = at, c = condition }, model)
	table.insert(made, model.Parent :: Instance)
	return model
end

local function mountOf(model: Model): Attachment
	return (model.PrimaryPart :: BasePart):FindFirstChild("Mount") :: Attachment
end

describe("PartServerService with the finished models", function()
	it("gives a part the look of the side it goes on", function()
		local root = addCar("c1", {
			corner_fl = CFrame.new(-2, 1, -4) * CFrame.Angles(0, math.pi, 0),
			corner_fr = CFrame.new(2, 1, -4),
		})
		local left = add("p1", "corner_front", Places.onCar("c1", "corner_fl"), 100)
		local right = add("p2", "corner_front", Places.onCar("c1", "corner_fr"), 100)

		expect(left.Name).toBe("corner_front_l")
		expect(right.Name).toBe("corner_front_r")
		-- The device still knows it as the same thing, in one piece.
		expect(right:GetAttribute("Uid")).toBe("p2")
		expect(CollectionService:HasTag(right, PartSharedService.CarPartTag)).toBe(true)
		expect(right:FindFirstChild("Hub")).never.toBeNil()
		expect(#right:GetChildren()).toBe(2)
		local place = root.CFrame * CFrame.new(2, 1, -4)
		expect(mountOf(right).WorldCFrame:FuzzyEq(place, 1e-3)).toBe(true)
		-- What stands up on the car stands up on both sides, and its strut is
		-- nearer to the middle of the car than its hub.
		for _, model in { left, right } do
			local strut, hub =
				model:FindFirstChild("Strut") :: BasePart, model:FindFirstChild("Hub") :: BasePart
			local middle = root.Position.X
			expect(math.abs(strut.Position.X - middle)).toBeLessThan(
				math.abs(hub.Position.X - middle)
			)
			expect(strut.Position.Y).toBeGreaterThan(hub.Position.Y)
		end
	end)

	it("shows a broken part with its picture, but rusty", function()
		addCar("c1", { battery = CFrame.new(1, 2, -5) })
		local whole = add("p1", "battery_std", Places.onCar("c1", "battery"), 100)
		local broken = add("p2", "battery_std", "world", 0)

		local clean, dirty = whole.PrimaryPart :: MeshPart, broken.PrimaryPart :: MeshPart
		expect(clean:FindFirstChild("RustyTwin")).toBeNil()
		expect(clean.Transparency).toBe(0)
		local twin = dirty:FindFirstChild("RustyTwin") :: BasePart
		expect(dirty.Transparency).toBe(1)
		expect(twin.CFrame).toEqual(dirty.CFrame)
		local mesh = twin:FindFirstChildOfClass("SpecialMesh") :: SpecialMesh
		expect(mesh.TextureId).toBe(clean.TextureID)
		expect(mesh.VertexColor.X).toBeGreaterThan(mesh.VertexColor.Z)
	end)
end)
