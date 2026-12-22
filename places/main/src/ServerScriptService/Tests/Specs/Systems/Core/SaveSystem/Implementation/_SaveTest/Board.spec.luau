--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SaveTest =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest")

const PART_COUNT = 55

-- The board as the game starts it. What its buttons do is in SaveTrial.spec:
-- a spec can't press a ClickDetector.
describe("the save test's board", function()
	local area: Instance

	beforeEach(function()
		SaveTest:Start()
		area = workspace:FindFirstChild("SaveTest") :: Instance
	end)

	afterEach(function()
		area:Destroy()
	end)

	it("has a tile with a name and a state for each of the 55 parts", function()
		local tileCount = 0
		for _, item in area:GetDescendants() do
			if item:IsA("Frame") then
				tileCount += 1
				expect((item:FindFirstChild("Name") :: TextLabel).Text).never.toBe("")
				expect((item:FindFirstChild("State") :: TextLabel).Text).toContain("%")
			end
		end

		expect(tileCount).toBe(PART_COUNT)
	end)

	it("has SAVE, MIX UP and LOAD in front of it, from left to right", function()
		local wall = area:FindFirstChild("Board") :: BasePart
		local places: { Vector3 } = {}
		for number, name in { "SAVE", "MIX UP", "LOAD" } do
			local button = area:FindFirstChild(name) :: BasePart
			expect(button:FindFirstChildOfClass("ClickDetector")).never.toBeNil()
			places[number] = wall.CFrame:PointToObjectSpace(button.Position)
			-- The front of a part looks along its -Z.
			expect(places[number].Z).toBeLessThan(0)
		end

		-- So whoever stands in front has +X on the left.
		expect(places[1].X).toBeGreaterThan(places[2].X)
		expect(places[2].X).toBeGreaterThan(places[3].X)
	end)
end)
