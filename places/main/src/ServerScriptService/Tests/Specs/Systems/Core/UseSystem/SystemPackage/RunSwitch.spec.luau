--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RunSwitch =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/RunSwitch")

const STEP = 0.1

local run: RunSwitch.RunSwitch

local function pass(seconds: number, isMoving: boolean, canRun: boolean)
	for _ = 1, math.round(seconds / STEP) do
		run:Update(STEP, isMoving, canRun)
	end
end

describe("RunSwitch", function()
	beforeEach(function()
		run = RunSwitch.new()
	end)

	it("runs while the key is held, however long the player stands", function()
		expect(run:IsWanted()).toBe(false)
		run:Hold(true)
		pass(5, false, true)
		expect(run:IsWanted()).toBe(true)
		run:Hold(false)
		expect(run:IsWanted()).toBe(false)
	end)

	it("switches on and off with each press of the button", function()
		run:Press()
		pass(10, true, true)
		expect(run:IsWanted()).toBe(true)
		run:Press()
		expect(run:IsWanted()).toBe(false)
	end)

	it("lets a player press first and then walk off", function()
		pass(5, false, true)
		run:Press()
		pass(0.5, false, true)
		pass(3, true, true)
		expect(run:IsWanted()).toBe(true)
	end)

	it("is over when the player stands still, but not when they turn round", function()
		run:Press()
		pass(3, true, true)
		pass(0.5, false, true)
		expect(run:IsWanted()).toBe(true)
		pass(1, true, true)
		pass(1.1, false, true)
		expect(run:IsWanted()).toBe(false)
	end)

	it("is over once the player can't run", function()
		run:Press()
		pass(1, true, true)
		pass(STEP, true, false)
		pass(1, true, true)
		expect(run:IsWanted()).toBe(false)
	end)
end)
