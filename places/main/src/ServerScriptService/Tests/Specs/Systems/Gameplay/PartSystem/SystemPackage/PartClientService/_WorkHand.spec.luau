--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WorkHand = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_WorkHand"
)

-- Up in the air, away from everything the open place holds
const GRIP = Vector3.new(4000, 900, -3900)
-- The arm of somebody who looks along -Z: to the right, down and nearer
const ARM = Vector3.new(1, -0.8, 0.9)

local hand: WorkHand.WorkHand

beforeEach(function()
	hand = WorkHand.new(Color3.fromRGB(20, 90, 200))
end)

afterEach(function()
	hand:Destroy()
end)

-- The way to the thumb when the handle has gone round this far, in degrees
local function thumbAt(degrees: number): Vector3
	return CFrame.Angles(0, 0, math.rad(degrees)).UpVector
end

local function angleBetween(one: CFrame, other: CFrame): number
	return math.deg((select(2, one:ToObjectSpace(other):ToAxisAngle())))
end

describe("the hand on a tool", function()
	it("is around the handle, with the wrist to the elbow", function()
		for degrees = 0, 360, 30 do
			hand:Place(GRIP, thumbAt(degrees), ARM)

			local fist = hand.Fist:GetPivot()
			expect(fist.Position:FuzzyEq(GRIP, 0.01)).toBe(true)
			expect(fist.UpVector:FuzzyEq(thumbAt(degrees), 0.001)).toBe(true)
			-- -Z looks away from the wrist.
			expect((-fist.LookVector):Dot(ARM)).toBeGreaterThan(0)
		end
	end)

	it("never flips while the handle goes round", function()
		local before = WorkHand.turnOf(thumbAt(0), ARM)
		for degrees = 3, 360, 3 do
			local now = WorkHand.turnOf(thumbAt(degrees), ARM)
			expect(angleBetween(before, now)).toBeLessThan(12)
			before = now
		end
	end)

	it("has a sleeve from the wrist to the elbow", function()
		for degrees = 0, 360, 45 do
			hand:Place(GRIP, thumbAt(degrees), ARM)

			local sleeve = hand.Sleeve:GetPivot()
			expect(sleeve.LookVector:FuzzyEq(ARM.Unit, 0.001)).toBe(true)
			expect((sleeve.Position - GRIP).Magnitude).toBeLessThan(0.45)
		end
	end)

	it("is still a hand when the arm lies along the handle", function()
		local turn = WorkHand.turnOf(Vector3.yAxis, Vector3.new(0, 3, 0))

		expect(turn.UpVector:FuzzyEq(Vector3.yAxis, 0.001)).toBe(true)
		expect(turn.LookVector.Magnitude).toBeCloseTo(1)
		expect(turn.LookVector:Dot(Vector3.yAxis)).toBeCloseTo(0)
	end)

	it("holds still and is in nobody's way", function()
		for _, piece in hand.Model:GetDescendants() do
			if piece:IsA("BasePart") then
				expect(piece.Anchored).toBe(true)
				for _, is in { piece.CanCollide, piece.CanQuery, piece.CanTouch } do
					expect(is).toBe(false)
				end
			end
		end
	end)
end)
