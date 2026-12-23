--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BoltRing = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_BoltRing"
)

const WIDTH = 60

local layer: Frame
local ring: BoltRing.BoltRing

beforeEach(function()
	layer = Instance.new("Frame")
	ring = BoltRing.new(layer, layer)
	ring:Resize(WIDTH)
end)

afterEach(function()
	ring:Destroy()
	layer:Destroy()
end)

describe("BoltRing.Show", function()
	it("has a ring round a loose bolt and no paint", function()
		ring:Show(0, 0)
		expect(ring.Band.Visible).toBe(true)
		expect(ring.Paint.Visible).toBe(false)
		expect(ring.TurnSign.Visible).toBe(true)
	end)

	it("makes the done steps thicker than the others", function()
		ring:Show(3, 3)
		expect(ring.Segments[3].Thickness).toBeGreaterThan(ring.Segments[4].Thickness)
	end)

	it("takes the ring away from a tight bolt, and paints it", function()
		ring:Show(8, 8)
		expect(ring.Band.Visible).toBe(false)
		expect(ring.Segments[1].Visible).toBe(false)
		expect(ring.Paint.Visible).toBe(true)
		expect(ring.TickSign.Visible).toBe(true)
	end)

	it("brings the ring back when a tight bolt is loosened", function()
		ring:Show(8, 8)
		ring:Show(7.5, 7.5)
		expect(ring.Band.Visible).toBe(true)
		expect(ring.Growing.Visible).toBe(true)
		expect(ring.Paint.Visible).toBe(false)
	end)
end)

describe("BoltRing's own bolt head", function()
	it("is there only with a size, or away from the bolt", function()
		ring:Place(Vector2.new(100, 100), Vector2.new(100, 100), WIDTH)
		expect(ring.Head.Visible).toBe(false)
		ring:ShowSize(19)
		expect(ring.Head.Visible).toBe(true)
		ring:ShowSize(nil)
		ring:Place(Vector2.new(100, 100), Vector2.new(140, 100), WIDTH)
		expect(ring.Head.Visible).toBe(true)
	end)
end)
