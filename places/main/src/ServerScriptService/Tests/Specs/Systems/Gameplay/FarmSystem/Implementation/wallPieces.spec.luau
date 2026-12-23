--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const wallPieces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/wallPieces"
)

local function areaOf(pieces: { wallPieces.Piece }): number
	local area = 0
	for _, piece in pieces do
		area += piece.Size.X * piece.Size.Y
	end
	return area
end

local function covers(pieces: { wallPieces.Piece }, along: number, up: number): boolean
	for _, piece in pieces do
		local offset = Vector2.new(along, up) - piece.Middle
		if math.abs(offset.X) <= piece.Size.X / 2 and math.abs(offset.Y) <= piece.Size.Y / 2 then
			return true
		end
	end
	return false
end

describe("wallPieces", function()
	it("leaves a wall without openings in one piece", function()
		local pieces = wallPieces(40, 12, {})
		expect(#pieces).toBe(1)
		expect(pieces[1].Size).toEqual(Vector2.new(40, 12))
		expect(pieces[1].Middle).toEqual(Vector2.new(0, 6))
	end)

	it("cuts a door and a window out of it", function()
		-- The window comes first in the list and last on the wall.
		local pieces = wallPieces(40, 12, {
			{ At = 10, Width = 4, Bottom = 4, Top = 8 },
			{ At = -5, Width = 4, Bottom = 0, Top = 7 },
		})
		expect(areaOf(pieces)).toBeCloseTo(40 * 12 - 4 * 4 - 4 * 7)
		expect(covers(pieces, -5, 3)).toBe(false)
		expect(covers(pieces, -5, 9)).toBe(true)
		expect(covers(pieces, 10, 6)).toBe(false)
		expect(covers(pieces, 10, 2)).toBe(true)
		expect(covers(pieces, 10, 10)).toBe(true)
		expect(covers(pieces, 0, 1)).toBe(true)
	end)

	it("lets an opening reach the end of the wall and its top", function()
		local pieces = wallPieces(20, 10, { { At = 5, Width = 10, Bottom = 0, Top = 10 } })
		expect(#pieces).toBe(1)
		expect(pieces[1].Size).toEqual(Vector2.new(10, 10))
	end)
end)
