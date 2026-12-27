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
	FarCover = 0.8,
	Brightness = 4,
	Range = 30,
	Lamp = Vector3.new(6, 12, 16),
	Aim = 5,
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

	it("puts a lamp on the side of the car, and it looks at the thing", function()
		for _, toCar in { Vector3.xAxis, Vector3.zAxis, -Vector3.xAxis } do
			setShine(thing, 1, PLACE.Position + 100 * toCar + Vector3.new(0, 3, 0), LOOK)
			local lamp = (getLight() :: SpotLight).Parent :: Attachment
			local off = lamp.WorldPosition - PLACE.Position
			expect(off:Dot(toCar)).toBeCloseTo(LOOK.Lamp.Z, 2)
			expect(off:Dot(-toCar:Cross(Vector3.yAxis))).toBeCloseTo(LOOK.Lamp.X, 2)
			expect(off.Y).toBeCloseTo(LOOK.Lamp.Y, 2)
			local aim = PLACE.Position + Vector3.new(0, LOOK.Aim, 0)
			local ahead = lamp.WorldCFrame:PointToObjectSpace(aim)
			expect(Vector2.new(ahead.X, ahead.Y).Magnitude).toBeLessThan(0.01)
			expect(ahead.Z).toBeLessThan(0)
		end
	end)

	it("is as bright as the headlights show the thing", function()
		setShine(thing, 0.5, FAR, LOOK)
		local light = getLight() :: SpotLight
		expect(light.Brightness).toBeCloseTo(2, 3)
		setShine(thing, 1, FAR, LOOK)
		expect(light.Brightness).toBeCloseTo(4, 3)
	end)

	it("has more colour over it from far away, where nobody sees its fur", function()
		setShine(thing, 1, FAR, LOOK)
		local cover = thing:FindFirstChildWhichIsA("Highlight", true) :: Highlight
		expect(cover.FillTransparency).toBeCloseTo(1 - LOOK.FarCover, 3)
		setShine(thing, 1, PLACE.Position + Vector3.new(20, 0, 0), LOOK)
		expect(cover.FillTransparency).toBeGreaterThan(1 - LOOK.FarCover)
		expect(cover.FillTransparency).toBeLessThan(1)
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
