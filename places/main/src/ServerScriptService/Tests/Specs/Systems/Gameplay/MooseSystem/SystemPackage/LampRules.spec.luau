--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LampRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/SystemPackage/LampRules"
)

const CAR = CFrame.new(40, 12, -300) * CFrame.Angles(0, 1, 0)
-- How far a moose sign stands to the side of a van in its lane
const SIGN = 21

local function shareAt(ahead: number, aside: number): number
	return LampRules.shareAt(CAR, CAR * Vector3.new(aside, 0, -ahead))
end

describe("LampRules", function()
	it("lights what stands on the road fully, as far as the bright patch goes", function()
		for _, ahead in { 12, 60, 143 } do
			expect(shareAt(ahead, 0)).toBeCloseTo(1, 3)
		end
	end)

	it("gets weaker with the distance, down to nothing", function()
		local nearer = 1
		for ahead = 150, 310, 20 do
			local share = shareAt(ahead, 0)
			expect(share).toBeLessThan(nearer)
			expect(share).toBeGreaterThan(0)
			nearer = share
		end
		expect(shareAt(321, 0)).toBeCloseTo(0, 3)
		expect(shareAt(900, 0)).toBe(0)
	end)

	it("shows a sign beside the road until the van is almost there", function()
		expect(shareAt(280, SIGN)).toBeGreaterThan(0.2)
		expect(shareAt(100, SIGN)).toBeCloseTo(1, 3)
		expect(shareAt(35, SIGN)).toBeCloseTo(1, 3)
		expect(shareAt(20, SIGN)).toBeLessThan(shareAt(35, SIGN))
		expect(shareAt(5, SIGN)).toBe(0)
	end)

	it("reaches as far to the left as to the right", function()
		for _, ahead in { 20, 100, 250 } do
			expect(shareAt(ahead, -45)).toBeCloseTo(shareAt(ahead, 45), 3)
		end
	end)

	it("leaves everything behind the car dark", function()
		expect(shareAt(-1, 0)).toBe(0)
		expect(shareAt(-60, 0)).toBe(0)
	end)

	it("is the same for a car that climbs, and for a place that lies higher", function()
		local place = CAR * Vector3.new(8, 0, -230)
		local flat = LampRules.shareAt(CAR, place)
		expect(LampRules.shareAt(CAR * CFrame.Angles(0.2, 0, 0), place)).toBeCloseTo(flat, 3)
		expect(LampRules.shareAt(CAR, place + Vector3.new(0, 15, 0))).toBeCloseTo(flat, 3)
	end)

	it("lights nothing from a car that stands on its nose", function()
		local onNose = CAR * CFrame.Angles(-math.pi / 2, 0, 0)
		expect(LampRules.shareAt(onNose, CAR * Vector3.new(0, 0, -20))).toBe(0)
	end)
end)
