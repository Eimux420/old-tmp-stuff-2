--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DirtCodec =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/DirtSystem/SystemPackage/DirtCodec")

describe("DirtCodec", function()
	it("carries the layout, the state, and changes through a buffer", function()
		local cells = {
			{ Position = Vector3.new(1.234, -2.5, 3.001), Normal = Vector3.new(0, 1, 0) },
			{ Position = Vector3.new(-4, 0.5, 6), Normal = Vector3.new(0.6, 0, -0.8) },
		}

		local layoutVehicle, decodedCells = DirtCodec.decodeLayout(DirtCodec.encodeLayout(7, cells))
		local stateVehicle, kinds, amounts =
			DirtCodec.decodeState(DirtCodec.encodeState(7, { "Dust", "Mud" }, { 0.5, 1 }))
		local changesVehicle, changes =
			DirtCodec.decodeChanges(DirtCodec.encodeChanges(7, { [2] = 0.25 }))

		expect({ layoutVehicle, stateVehicle, changesVehicle }).toEqual({ 7, 7, 7 })
		expect(#decodedCells).toBe(2)
		for cellId, cell in cells do
			expect((decodedCells[cellId].Position - cell.Position).Magnitude).toBeLessThan(0.01)
			expect((decodedCells[cellId].Normal - cell.Normal).Magnitude).toBeLessThan(0.02)
		end
		expect(kinds).toEqual({ "Dust", "Mud" })
		expect(amounts[1]).toBeCloseTo(0.5, 2)
		expect(amounts[2]).toBe(1)
		expect(changes[1]).toBeNil()
		expect(changes[2]).toBeCloseTo(0.25, 2)
	end)
end)
