--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const setShine =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/SystemPackage/setShine")

const PLACE = CFrame.new(40, 300, -20) * CFrame.Angles(0, 1, 0)
const FAR = PLACE.Position + Vector3.new(200, 0, 0)
const LOOK: setShine.Look = {
	Colour = Color3.new(1, 1, 1),
	Brightness = 4,
	Range = 30,
	Before = 16,
	Up = 7,
}

describe("setShine", function()
	local thing: Model

	local function getLight(): SpotLight?
		return thing:FindFirstChildWhichIsA("SpotLight", true)
	end

	beforeEach(function()
		thing = Instance.new("Model")
		local post = Instance.new("Part")
		post.Anchored = true
		post.Parent = thing
		thing.WorldPivot = CFrame.identity
		thing:PivotTo(PLACE)
		thing.Parent = workspace
	end)

	afterEach(function()
		thing:Destroy()
	end)

	it("puts a lamp between the car and the thing, however near the car is", function()
		for _, distance in { 300, 40, 12 } do
			setShine(thing, 1, PLACE.Position + Vector3.new(distance, 2, 0), LOOK)
			local lamp = (getLight() :: SpotLight).Parent :: Attachment
			local way = lamp.WorldPosition - PLACE.Position
			expect(way.X).toBeGreaterThan(0)
			expect(way.X).toBeLessThan(distance / 2)
			expect(way.X).toBeLessThanOrEqual(LOOK.Before + 0.01)
			expect(way.Y).toBeCloseTo(LOOK.Up, 2)
			expect(lamp.WorldCFrame.LookVector.X).toBeCloseTo(-1, 3)
		end
	end)

	it("is as bright as the headlights show the thing", function()
		setShine(thing, 0.5, FAR, LOOK)
		local light = getLight() :: SpotLight
		expect(light.Brightness).toBeCloseTo(2, 3)
		setShine(thing, 1, FAR, LOOK)
		expect(light.Brightness).toBeCloseTo(4, 3)
	end)

	it("leaves nothing behind when no car shows the thing", function()
		setShine(thing, 1, FAR, LOOK)
		setShine(thing, 0, FAR, LOOK)
		expect(getLight()).toBeNil()
		expect(thing:FindFirstChildWhichIsA("Highlight", true)).toBeNil()
	end)

	it("waits while no part of the thing is on this device", function()
		thing:ClearAllChildren()
		setShine(thing, 1, FAR, LOOK)
		expect(#thing:GetDescendants()).toBe(0)
	end)
end)
