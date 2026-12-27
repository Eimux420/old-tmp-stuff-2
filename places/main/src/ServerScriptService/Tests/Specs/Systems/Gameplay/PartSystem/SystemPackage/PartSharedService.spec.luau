--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PartSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartSharedService"
)

describe("PartSharedService", function()
	it("writes the place of a fitted part as saved farms hold it, and reads it back", function()
		local at = PartSharedService:AtSlot("v1", "wheel_fl")

		expect(at).toBe("car:v1:wheel_fl")
		expect({ PartSharedService:ReadSlot(at) }).toEqual({ "v1", "wheel_fl" })
	end)

	it("does the same for a slot on an engine stand", function()
		local at = PartSharedService:AtStand("a.engine", "pistons")

		expect(at).toBe("stand:a.engine:pistons")
		expect({ PartSharedService:ReadSlot(at) }).toEqual({ "a.engine", "pistons" })
	end)

	it.each({
		{ At = "world" },
		{ At = "hands:12345" },
		{ At = "box:a.motor" },
	})("finds no car for a part at $At", function(row)
		expect(PartSharedService:ReadSlot(row.At)).toBeNil()
	end)

	it("reads the steps from every stop a client sends", function()
		local read: { number? } = {}
		for steps = 1, 8 do
			table.insert(read, PartSharedService:ReadStop(PartSharedService:StopMode(steps)))
		end

		expect(read).toEqual({ 1, 2, 3, 4, 5, 6, 7, 8 })
	end)

	it.each({
		{ Mode = "stop" },
		{ Mode = "stop0" },
		{ Mode = "stop9" },
		{ Mode = "stop12" },
		{ Mode = "tighten" },
	})("takes $Mode for no stop", function(row)
		expect(PartSharedService:ReadStop(row.Mode)).toBeNil()
	end)

	it("says of a part and of its slot that it is broken", function()
		expect(PartSharedService:PartName("battery_std")).toBe("Battery")
		expect(PartSharedService:PartName("battery_std", true)).toBe("Broken battery")
		PartSharedService:SetSides({ corner_fr = "right" })
		expect(PartSharedService:SlotName("corner_fr", true)).toBe("Broken front corner, right")
		PartSharedService:SetSides({})
	end)

	it("turns the best view of a slot along with its car", function()
		PartSharedService:SetViews({ battery = Vector3.new(0, 1, -1) })
		local car = Instance.new("Part")
		car.CFrame = CFrame.Angles(0, math.pi, 0)
		local battery, wheel = Instance.new("Attachment"), Instance.new("Attachment")
		battery.Name, wheel.Name = "battery", "wheel_fl"
		battery.Parent, wheel.Parent = car, car

		local view = PartSharedService:ViewOf(battery) :: Vector3
		expect((view - Vector3.new(0, 1, 1)).Magnitude < 0.001).toBe(true)
		expect(PartSharedService:ViewOf(wheel)).toBeNil()

		car:Destroy()
		PartSharedService:SetViews({})
	end)
end)
