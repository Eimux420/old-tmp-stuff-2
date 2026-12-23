--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const StoveView = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/StoveView"
)
const buildHouse = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildHouse"
)

describe("StoveView", function()
	local made: { Instance } = {}

	afterEach(function()
		for _, thing in made do
			thing:Destroy()
		end
		made = {}
	end)

	local function newView(): (StoveView.StoveView, Model)
		local parent = Instance.new("Folder")
		table.insert(made, parent)
		local house = buildHouse.build(parent, CFrame.new(0, 5, 0))
		local stove = house:FindFirstChild("Stove") :: Model
		return StoveView.new(stove, house:FindFirstChild("Woodbox") :: Model), stove
	end

	it("has its button at the same place on the finished stove", function()
		local grey = newView()
		local models = FarmModels.build()
		models.Parent = ReplicatedStorage
		table.insert(made, models)

		local finished = newView()

		expect((finished.Door.Position - grey.Door.Position).Magnitude).toBeLessThan(0.001)
		expect(grey.Door.Transparency).toBe(0)
		expect(finished.Door.Transparency).toBe(1)
	end)

	it("glows in the finished stove only while it burns", function()
		local models = FarmModels.build({ "stove" })
		models.Parent = ReplicatedStorage
		table.insert(made, models)
		local view, stove = newView()
		local fire = stove:FindFirstChild("GlowFire", true) :: BasePart

		StoveView.show(view, false, 10)
		expect(fire.Transparency).toBe(1)
		StoveView.show(view, true, 9)

		expect(fire.Transparency).toBe(0)
		expect(view.Light.Enabled).toBe(true)
		expect(view.Fire.Enabled).toBe(false)
	end)

	it("shows flames at the grey stove", function()
		local view = newView()
		StoveView.show(view, true, 9)
		expect(view.Fire.Enabled).toBe(true)
	end)
end)
