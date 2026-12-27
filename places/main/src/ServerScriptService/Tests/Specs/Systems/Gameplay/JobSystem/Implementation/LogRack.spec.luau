--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackDoor = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_BackDoor"
)
const LogRack =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/Implementation/LogRack")
const Logs =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Logs")

local bed: BasePart

-- The middle of every log on the bed, seen from the middle of the bed's top
local function middles(): { Vector3 }
	local list: { Vector3 } = {}
	local top = bed.CFrame * CFrame.new(0, bed.Size.Y / 2, 0)
	for _, log in bed:GetChildren() do
		local part = log:FindFirstChildWhichIsA("BasePart")
		assert(part, "a log has a look")
		table.insert(list, top:PointToObjectSpace(part.Position))
	end
	return list
end

beforeEach(function()
	local village = Instance.new("Folder")
	BackDoor.build(village, CFrame.new(100, 0, 50) * CFrame.Angles(0, 1, 0))
	bed = (village:FindFirstChild("LogRack") :: Model).PrimaryPart :: BasePart
end)

describe("LogRack.show", function()
	it("shows as many logs as there are, and takes them away again", function()
		LogRack.show(bed, 3)
		expect(#bed:GetChildren()).toBe(3)
		LogRack.show(bed, 12)
		expect(#bed:GetChildren()).toBe(12)
		LogRack.show(bed, 0)
		expect(#bed:GetChildren()).toBe(0)
	end)

	it("stops when the rack is full", function()
		LogRack.show(bed, LogRack.Most + 20)
		expect(#bed:GetChildren()).toBe(LogRack.Most)
	end)

	it("lays them on the bed, and none into another", function()
		LogRack.show(bed, LogRack.Most)
		local list = middles()
		for number, middle in list do
			expect(middle.Y).toBeGreaterThan(Logs.Width / 2 - 0.01)
			expect(math.abs(middle.X) + Logs.Width / 2).toBeLessThan(bed.Size.X / 2 + 0.01)
			for other = number + 1, #list do
				expect((middle - list[other]).Magnitude).toBeGreaterThan(Logs.Width - 0.01)
			end
		end
	end)
end)
