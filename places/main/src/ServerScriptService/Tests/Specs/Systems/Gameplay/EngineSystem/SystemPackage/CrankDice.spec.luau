--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CrankDice = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/CrankDice"
)

-- Twenty rolls at even chances, as a word of 1s and 0s.
local function roll(dice: CrankDice.CrankDice): string
	local luck = {}
	for i = 1, 20 do
		luck[i] = if dice:Roll(0.5) then "1" else "0"
	end
	return table.concat(luck)
end

describe("CrankDice", function()
	it("rolls the same luck on both sides, however long each crank took there", function()
		local server, driver = CrankDice.new(7), CrankDice.new(7)
		server:StartCrank()
		driver:StartCrank()
		expect(roll(driver)).toBe(roll(server))

		-- One side rolled once more before it heard that Start was let go.
		server:Roll(0.5)
		server:StartCrank()
		driver:StartCrank()
		expect(roll(driver)).toBe(roll(server))
	end)

	it("rolls fresh luck for every crank", function()
		local dice = CrankDice.new(7)
		dice:StartCrank()
		local first = roll(dice)
		dice:StartCrank()
		expect(roll(dice)).never.toBe(first)
	end)

	it("keeps the luck of a press that was too short to roll", function()
		local pressed, untouched = CrankDice.new(7), CrankDice.new(7)
		pressed:StartCrank()
		pressed:StartCrank()
		untouched:StartCrank()
		expect(roll(pressed)).toBe(roll(untouched))
	end)

	it("lets a side that lost count join in again from the seed", function()
		local server, driver = CrankDice.new(7), CrankDice.new(7)
		server:StartCrank()
		server:Roll(0.5)
		driver.Seed = server.Seed
		server:StartCrank()
		driver:StartCrank()
		expect(roll(driver)).toBe(roll(server))
	end)
end)
