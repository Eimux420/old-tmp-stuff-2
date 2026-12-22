--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SaveTrial = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest/SaveTrial"
)
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const PART_COUNT = 55

describe("SaveTrial", function()
	local trial: SaveTrial.SaveTrial

	beforeEach(function()
		trial = SaveTrial.new(Random.new(1995))
	end)

	it("has all 55 parts, and nothing to compare them with yet", function()
		expect(#trial.Live.farms.main.parts).toBe(PART_COUNT)
		expect(trial:IsSame(1)).toBeNil()
		expect(trial:CountSame()).toBe(0)
	end)

	it("brings all 55 parts back after they were mixed up", function()
		expect(trial:Save()).toContain("Saved: 55 parts")
		local saved = deepCopy(trial.Live.farms.main)
		expect(trial:CountSame()).toBe(PART_COUNT)

		expect(trial:MixUp()).toContain("0 of 55 parts are the same")
		expect(trial:CountSame()).toBe(0)

		expect(trial:Load()).toBe("55 of 55 parts are the same again.")
		expect(trial.Live.farms.main).toEqual(saved)
	end)

	it("brings back the farm that was saved last", function()
		trial:Save()
		trial:MixUp()
		trial:Save()
		local saved = deepCopy(trial.Live.farms.main)
		trial:MixUp()

		trial:Load()

		expect(trial.Live.farms.main).toEqual(saved)
		expect(trial:CountSame()).toBe(PART_COUNT)
	end)

	it("counts a part as changed when one field is different", function()
		trial:Save()
		local parts = trial.Live.farms.main.parts
		parts[3].at = "box:c99"
		parts[7].q = nil
		parts[7].p = { 1, 2, 3 }

		expect(trial:IsSame(3)).toBe(false)
		expect(trial:IsSame(7)).toBe(false)
		expect(trial:CountSame()).toBe(PART_COUNT - 2)
	end)

	it("has nothing to load before the first save", function()
		local before = trial.Live

		expect(trial:Load()).toContain("Press SAVE first")
		expect(trial.Live).toBe(before)
	end)

	it("can be saved, mixed up and loaded many times", function()
		for _ = 1, 20 do
			trial:MixUp()
			trial:Save()
			trial:MixUp()
			trial:Load()
			expect(trial:CountSame()).toBe(PART_COUNT)
		end
	end)
end)
