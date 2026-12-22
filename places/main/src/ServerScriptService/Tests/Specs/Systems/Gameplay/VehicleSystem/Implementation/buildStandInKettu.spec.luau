--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)

describe("buildStandInKettu", function()
	it("throws a shadow with its big parts and with nothing else", function()
		local throwing: { [string]: number } = {}
		for _, part in buildStandInKettu():GetDescendants() do
			if part:IsA("BasePart") and part.CastShadow then
				throwing[part.Name] = (throwing[part.Name] or 0) + 1
			end
		end

		expect(throwing).toEqual({
			Door = 2,
			Nose = 1,
			Pillar = 6,
			Roof = 1,
			Tail = 1,
			Tyre = 4,
			Wing = 2,
		})
	end)
end)
