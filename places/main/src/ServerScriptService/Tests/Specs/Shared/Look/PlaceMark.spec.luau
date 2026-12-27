--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PlaceMark = require("@game/ServerScriptService/Modules/Shared/Look/PlaceMark")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

-- What of the mark says where the place is
local function signs(mark: Frame): { string }
	local found: { string } = {}
	for _, piece in mark:GetDescendants() do
		if piece:IsA("Frame") and piece.Visible then
			if piece.Name == "Point" then
				table.insert(found, "Point")
			elseif piece.Name == "Icon" then
				table.insert(found, if piece.LayoutOrder == 1 then "Left" else "Right")
			end
		end
	end
	return found
end

describe("placeMark", function()
	it("points down to a place that they see, and to the side of any other", function()
		const side = Vide.source(nil :: PlaceMark.Side?)
		const destroy, made = Vide.root(function()
			return PlaceMark.placeMark({
				Word = function()
					return "House"
				end,
				At = function()
					return Vector2.new(300, 200)
				end,
				Side = side,
				IsShown = function()
					return true
				end,
			})
		end)
		const mark = made :: Frame
		expect(mark.Position).toEqual(UDim2.fromOffset(300, 200))
		expect(signs(mark)).toEqual({ "Point" })
		side("Left")
		expect(signs(mark)).toEqual({ "Left" })
		side("Right")
		expect(signs(mark)).toEqual({ "Right" })
		destroy()
	end)
end)
