--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const Logs =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Logs")

const PLACE = CFrame.new(20, 5, -8) * CFrame.Angles(0, 0.7, 0)

-- How big all parts of a log are together, along the log and across it
local function measure(): (Vector3, { BasePart })
	local log = Instance.new("Model")
	local parts = Logs.newBuilder()(log, PLACE)
	local most = Vector3.zero
	for _, part in parts do
		local at = PLACE:ToObjectSpace(part.CFrame)
		most = most:Max(at.Position:Abs() + at:VectorToWorldSpace(part.Size / 2):Abs())
	end
	return 2 * most, parts
end

describe("the look of a log", function()
	it("is as long and as thick as it says, and nobody bumps into it", function()
		local size, parts = measure()
		expect(math.abs(size.X - Logs.Length)).toBeLessThan(0.1)
		expect(math.abs(size.Y - Logs.Width)).toBeLessThan(0.1)
		expect(math.abs(size.Z - Logs.Width)).toBeLessThan(0.1)
		for _, part in parts do
			expect(part.CanCollide).toBe(false)
			expect(part.CanQuery).toBe(false)
		end
	end)

	it("is the same size with the finished model", function()
		local folder = FarmModels.build({ "log" })
		folder.Parent = ReplicatedStorage
		local size, parts = measure()
		folder:Destroy()
		expect(#parts).toBe(1)
		expect(math.abs(size.X - Logs.Length)).toBeLessThan(0.1)
		expect(math.abs(size.Y - Logs.Width)).toBeLessThan(0.1)
		expect(math.abs(size.Z - Logs.Width)).toBeLessThan(0.1)
	end)
end)
