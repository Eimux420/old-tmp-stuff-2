--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DirtField =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/DirtSystem/SystemPackage/DirtField")
const DirtTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/DirtSystem/SystemPackage/DirtTypes")

const UP = Vector3.new(0, 1, 0)
const NOZZLE = Vector3.new(0, 5, 0)

--[[
	Every amount starts at exactly 1 and the threshold gives every cell the same
	kind, so the expected amounts can be worked out by hand.
]]
local function makeSettings(kind: DirtTypes.DirtKind): DirtTypes.DirtSettings
	return {
		CellSize = 1,
		SplatScale = 1,
		Dust = { MinAmount = 1, MaxAmount = 1, Hardness = 1, Color = Color3.new(1, 1, 1) },
		Mud = { MinAmount = 1, MaxAmount = 1, Hardness = 3, Color = Color3.new(0, 0, 0) },
		MudPattern = {
			LowBias = 0,
			PatchSize = 1,
			Threshold = if kind == "Mud" then -math.huge else math.huge,
		},
		WashedAt = 0.98,
		ResetDelay = 0,
		UpdatesPerSecond = 10,
	}
end

local function makeField(cells: { DirtTypes.Cell }, kind: DirtTypes.DirtKind)
	local field = DirtField.new(cells, makeSettings(kind))
	field:Dirty(Random.new(1))
	return field
end

local function sprayAt(center: Vector3, strength: number): DirtTypes.Spray
	return { Origin = NOZZLE, Center = center, Radius = 1, Strength = strength, EdgeStrength = 0.5 }
end

describe("DirtField", function()
	it.each({
		{ Case = "dust", Kind = "Dust", Strength = 0.5, Expected = 0.5 },
		{ Case = "mud, 3x harder", Kind = "Mud", Strength = 0.5, Expected = 1 - 0.5 / 3 },
		{ Case = "dust past clean", Kind = "Dust", Strength = 2, Expected = 0 },
	})("lowers a $Case cell by strength over time, never below clean", function(row)
		local field = makeField({ { Position = Vector3.zero, Normal = UP } }, row.Kind)

		field:Clean(sprayAt(Vector3.zero, row.Strength), 1)

		expect(field:GetAmount(1)).toBeCloseTo(row.Expected, 5)
	end)

	it("cleans only inside the spot, and less at its edge than at its center", function()
		local field = makeField({
			{ Position = Vector3.zero, Normal = UP },
			{ Position = Vector3.new(0.8, 0, 0), Normal = UP },
			{ Position = Vector3.new(1.2, 0, 0), Normal = UP },
		}, "Dust")

		field:Clean(sprayAt(Vector3.zero, 0.5), 1)

		expect(field:GetAmount(1)).toBeLessThan(field:GetAmount(2))
		expect(field:GetAmount(2)).toBeLessThan(1)
		expect(field:GetAmount(3)).toBe(1)
	end)

	it("leaves cells that face away from the nozzle dirty", function()
		local field = makeField({
			{ Position = Vector3.zero, Normal = UP },
			{ Position = Vector3.zero, Normal = -UP },
		}, "Dust")

		field:Clean(sprayAt(Vector3.zero, 0.5), 1)

		expect(field:GetAmount(1)).toBeLessThan(1)
		expect(field:GetAmount(2)).toBe(1)
	end)

	it("reports washed once, on the spray that passes the washed threshold", function()
		local field = makeField({ { Position = Vector3.zero, Normal = UP } }, "Dust")

		local afterHalf = field:Clean(sprayAt(Vector3.zero, 0.5), 1)
		local afterRest = field:Clean(sprayAt(Vector3.zero, 1), 1)
		local afterMore = field:Clean(sprayAt(Vector3.zero, 1), 1)

		expect({ afterHalf, afterRest, afterMore }).toEqual({ false, true, false })
	end)

	it("reports each changed cell once with its new amount, then nothing", function()
		local field = makeField({
			{ Position = Vector3.zero, Normal = UP },
			{ Position = Vector3.new(0.1, 0, 0), Normal = UP },
			{ Position = Vector3.new(5, 0, 0), Normal = UP },
		}, "Dust")
		field:Clean(sprayAt(Vector3.zero, 0.2), 1)
		field:Clean(sprayAt(Vector3.zero, 0.2), 1)

		local changes = field:TakeChanges()
		local laterChanges = field:TakeChanges()

		expect(changes).toEqual({ [1] = field:GetAmount(1), [2] = field:GetAmount(2) })
		expect(laterChanges).toEqual({})
	end)

	it("covers every cell again when dirtied, and drops changes from before", function()
		local field = makeField({
			{ Position = Vector3.zero, Normal = UP },
			{ Position = Vector3.new(3, 0, 0), Normal = UP },
		}, "Dust")
		field:Clean(sprayAt(Vector3.zero, 2), 1)

		field:Dirty(Random.new(2))

		expect(field:GetAmount(1)).toBeGreaterThan(0)
		expect(field:GetAmount(2)).toBeGreaterThan(0)
		expect(field:GetCleanFraction()).toBe(0)
		expect(field:TakeChanges()).toEqual({})
	end)
end)
