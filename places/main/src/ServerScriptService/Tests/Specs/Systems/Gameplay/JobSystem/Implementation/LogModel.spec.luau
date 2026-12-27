--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LogModel =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/Implementation/LogModel")

-- From one cargo place of the van to the next: beside it, and behind it
const ASIDE, BEHIND = 2.2, 2.7

describe("LogModel.new", function()
	it("is one loose thing with a block in it that can't roll", function()
		local log = LogModel.new()
		local core = log.PrimaryPart :: Part
		expect(core.Shape).toBe(Enum.PartType.Block)
		expect(core.Transparency).toBe(1)
		expect(core.CanCollide).toBe(true)
		local looks = 0
		for _, part in log:GetDescendants() do
			if part:IsA("BasePart") then
				expect(part.Anchored).toBe(false)
				if part ~= core then
					looks += 1
					expect(part.CanCollide).toBe(false)
					local weld = part:FindFirstChildWhichIsA("WeldConstraint")
					expect(weld and weld.Part0).toBe(core)
				end
			end
		end
		expect(looks).toBeGreaterThan(0)
	end)

	it("has room for another one beside it and behind it on the van", function()
		local log = LogModel.new()
		local size = (log:GetAttribute("Lies") :: CFrame):VectorToWorldSpace(log:GetExtentsSize())
		expect(math.abs(size.X)).toBeLessThan(ASIDE)
		expect(math.abs(size.Z)).toBeLessThan(BEHIND)
	end)
end)
