--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Upright = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/Upright"
)

-- Far above anything else in the place
const PLACE = Vector3.new(0, 100, 0)

local car: Model
local block: Part

describe("Upright", function()
	beforeEach(function()
		car = Instance.new("Model")
		block = Instance.new("Part")
		block.Size = Vector3.new(6, 3, 14)
		block.Position = PLACE
		block.Parent = car
		car.PrimaryPart = block
		car.Parent = workspace
	end)

	afterEach(function()
		car:Destroy()
	end)

	it("turns a car on its roof back over, with its nose the same way", function()
		car:PivotTo(CFrame.lookAlong(PLACE, Vector3.xAxis) * CFrame.Angles(0, 0, math.pi))
		block.AssemblyLinearVelocity = Vector3.new(0, 0, 60)

		expect(Upright.help(car)).toBe(true)

		local pivot = car:GetPivot()
		expect(pivot.UpVector.Y).toBeCloseTo(1, 3)
		expect(pivot.LookVector.X).toBeCloseTo(1, 3)
		expect(block.AssemblyLinearVelocity).toBe(Vector3.zero)
	end)

	it("leaves a car alone that drives on its wheels", function()
		block.AssemblyLinearVelocity = Vector3.new(0, 0, 60)

		expect(Upright.help(car)).toBe(false)
		expect(block.AssemblyLinearVelocity).toBe(Vector3.new(0, 0, 60))
	end)
end)
