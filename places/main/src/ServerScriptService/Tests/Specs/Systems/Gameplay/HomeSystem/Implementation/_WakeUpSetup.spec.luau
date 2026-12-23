--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FARM = "u1"
-- Longer than the screen takes to get white
const ALL_WHITE = 3

-- Each spec has services of its own, which start empty.
local FarmServerService: any
local PartServerService: any
local SurvivalServerService: any
-- Who was moved, who woke up, and how often the van came home
local moved: { any }
local awake: { any }
local vansHome: number

-- A model of one part that stands here.
local function newModel(at: Vector3): Model
	local model = Instance.new("Model")
	local part = Instance.new("Part")
	part.CFrame = CFrame.new(at)
	part.Parent = model
	model.PrimaryPart = part
	return model
end

-- Tables that stand in for a body and a player, as specs cannot make a real one.
local function newBody(): any
	local humanoid = { Sit = true }
	return {
		FindFirstChildOfClass = function(): any
			return humanoid
		end,
		PivotTo = function(self: any)
			table.insert(moved, self)
		end,
	}
end

local function newPlayer(): any
	return {
		Character = newBody(),
		RequestStreamAroundAsync = function() end,
		SetAttribute = function() end,
	}
end

describe("Waking up at home", function()
	beforeEach(function()
		jest.resetModules()
		moved, awake, vansHome = {}, {}, 0
		FarmServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
		)
		PartServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
		)
		SurvivalServerService = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
		)
		local farm = { Id = FARM }
		local house, stove = newModel(Vector3.zero), newModel(Vector3.new(10, 2, 0))
		FarmServerService.GetFarms = function(): any
			return { farm }
		end
		FarmServerService.GetFarm = function(): any
			return farm
		end
		FarmServerService.Find = function(_, _farmId: string, name: string): Model
			return if name == "House" then house else stove
		end
		FarmServerService.BringVanHome = function()
			vansHome += 1
		end
		PartServerService.Drop = function() end
		SurvivalServerService.WakeUp = function(_, player: any)
			table.insert(awake, player)
		end
		local setup: any = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/_WakeUpSetup"
		)
		setup:Init()
	end)

	it("brings a player to the stove, and the van to the gate", function()
		local anna = newPlayer()
		SurvivalServerService.Fainted:Fire(anna, "Warmth")
		expect(moved).toEqual({})
		task.wait(ALL_WHITE)

		expect(moved[1]).toBe(anna.Character)
		expect(awake[1]).toBe(anna)
		expect(vansHome).toBe(1)
	end)

	it("leaves a new body and the van where they are, and only wakes the player", function()
		local anna = newPlayer()
		SurvivalServerService.Fainted:Fire(anna, "Warmth")
		anna.Character = newBody()
		task.wait(ALL_WHITE)

		expect(#moved).toBe(0)
		expect(awake[1]).toBe(anna)
		expect(vansHome).toBe(0)
	end)
end)
