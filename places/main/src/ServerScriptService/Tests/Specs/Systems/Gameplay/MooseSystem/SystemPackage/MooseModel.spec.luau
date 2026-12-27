--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MooseCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/SystemPackage/MooseCatalog"
)
const MooseModel = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/SystemPackage/MooseModel"
)

const PLACE = CFrame.new(40, 300, -20) * CFrame.Angles(0, 1, 0)
const FEET = { "ShinFrontRight", "ShinFrontLeft", "ShinBackRight", "ShinBackLeft" }

local moose: MooseModel.MooseModel

local function find(name: string): BasePart
	return moose.Model:FindFirstChild(name) :: BasePart
end

local function footHeight(name: string): number
	local shin = find(name)
	return PLACE:PointToObjectSpace(shin.CFrame * Vector3.new(0, -shin.Size.Y / 2, 0)).Y
end

describe("MooseModel", function()
	beforeEach(function()
		moose = MooseModel.new()
		moose.Model.Parent = workspace
	end)

	afterEach(function()
		moose:Destroy()
	end)

	it("has the 13 meshes and the 10 joints of the finished model", function()
		expect(#MooseCatalog.Meshes).toBe(13)
		expect(#MooseCatalog.Joints).toBe(10)
		for _, mesh in MooseCatalog.Meshes do
			expect(find(mesh.Name)).never.toBeNil()
		end
	end)

	it("stands on its place with each mesh where the finished model has it", function()
		moose:Pose(PLACE, { Walked = 0, Pace = 0, IsShaking = false, Time = 0 })
		for _, mesh in MooseCatalog.Meshes do
			local middle = PLACE:PointToObjectSpace(find(mesh.Name).Position)
			expect((middle - mesh.Middle).Magnitude).toBeLessThan(0.01)
		end
	end)

	it("keeps its feet about on the ground, and one pair always near it", function()
		for walked = 0, 10, 0.5 do
			moose:Pose(PLACE, { Walked = walked, Pace = 1, IsShaking = false, Time = 0 })
			local lowest = math.huge
			for _, foot in FEET do
				local height = footHeight(foot)
				expect(height).toBeGreaterThan(-0.3)
				lowest = math.min(lowest, height)
			end
			expect(lowest).toBeLessThan(0.5)
		end
	end)

	it("moves the head when it shakes it, and not the body", function()
		moose:Pose(PLACE, { Walked = 0, Pace = 0, IsShaking = true, Time = 0.1 })
		local head = PLACE:ToObjectSpace(find("Head").CFrame)
		expect(math.abs(head.LookVector.X)).toBeGreaterThan(0.2)
		expect(PLACE:ToObjectSpace(find("Body").CFrame).LookVector.X).toBeCloseTo(0, 3)
	end)

	it("stands in the light of a car wherever it walks, until the car is gone", function()
		local look = { Walked = 0, Pace = 0, IsShaking = false, Time = 0 }
		for _, place in { PLACE, PLACE * CFrame.new(0, 0, -60) } do
			local car = place.Position + Vector3.new(0, 0, 100)
			moose:Pose(place, look)
			moose:SetLight(1, car)
			local light = moose.Model:FindFirstChildWhichIsA("SpotLight", true) :: SpotLight
			local lamp = light.Parent :: Attachment
			expect((lamp.WorldPosition - place.Position).Magnitude).toBeLessThan(20)
			expect(lamp.WorldPosition.Z).toBeGreaterThan(place.Position.Z + 5)
		end
		moose:SetLight(0, PLACE.Position)
		expect(moose.Model:FindFirstChildWhichIsA("SpotLight", true)).toBeNil()
	end)

	it("lets only its wall stop anything", function()
		for _, part in moose.Model:GetChildren() do
			local base = part :: BasePart
			expect(base.Anchored).toBe(true)
			expect(base.CanCollide).toBe(base.Name == "Wall")
		end
	end)
end)
