--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GlovedHand = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/GlovedHand"
)

-- Up in the air, away from everything the open place holds
const HERE = CFrame.new(4400, 900, -4000) * CFrame.Angles(0.4, 1, 0.2)
const ELBOW = HERE * Vector3.new(0.5, -1, 1.6)

local made: { GlovedHand.GlovedHand } = {}

afterEach(function()
	for _, hand in made do
		hand:Destroy()
	end
	table.clear(made)
end)

local function newHand(pose: GlovedHand.Pose, isLeft: boolean?): GlovedHand.GlovedHand
	local hand =
		GlovedHand.new({ Colour = Color3.new(0, 0, 1), Sleeve = 0.9, Pose = pose, IsLeft = isLeft })
	table.insert(made, hand)
	return hand
end

-- Where the middle of all the pieces of a glove is, seen from its place
local function middleOf(hand: GlovedHand.GlovedHand): Vector3
	local sum, count = Vector3.zero, 0
	for _, piece in hand.Glove:GetChildren() do
		if piece:IsA("BasePart") then
			sum += hand.Glove.CFrame:PointToObjectSpace(piece.Position)
			count += 1
		end
	end
	return sum / count
end

describe("a gloved hand", function()
	it("is only in the world while it is shown", function()
		local hand = newHand("Flat")
		expect(hand.Model:IsDescendantOf(workspace)).toBe(false)

		hand:Show(true)
		expect(hand.Model:IsDescendantOf(workspace)).toBe(true)

		hand:Show(false)
		expect(hand.Model:IsDescendantOf(workspace)).toBe(false)
	end)

	it("goes to its place with all its pieces, and the sleeve to the elbow", function()
		local hand = newHand("Flat")
		hand:Show(true)
		hand:Place(CFrame.new(HERE.Position), ELBOW)
		local before = middleOf(hand)

		hand:Place(HERE, ELBOW)

		expect(hand.Glove.CFrame:FuzzyEq(HERE, 0.001)).toBe(true)
		expect(middleOf(hand):FuzzyEq(before, 0.01)).toBe(true)
		local wrist = HERE * hand.Wrist
		expect(hand.Sleeve.Position:FuzzyEq(wrist, 0.01)).toBe(true)
		expect(hand.Sleeve.CFrame.LookVector:FuzzyEq((ELBOW - wrist).Unit, 0.001)).toBe(true)
	end)

	it("stands in nobody's way", function()
		local hand = newHand("Round")
		for _, piece in hand.Model:GetDescendants() do
			if piece:IsA("BasePart") then
				expect(piece.CanCollide or piece.CanQuery or piece.CanTouch).toBe(false)
			end
		end
	end)

	it("is the other way round on the left", function()
		local right, left = newHand("Flat"), newHand("Flat", true)
		right:Show(true)
		left:Show(true)
		local mirrored = middleOf(right) * Vector3.new(-1, 1, 1)
		expect(middleOf(left):FuzzyEq(mirrored, 0.001)).toBe(true)
	end)

	it("pinches a small thing between its thumb and its fingers", function()
		local hand = newHand("Pinch")
		-- How far each side's nearest joint is from the middle of the thing
		local thumb, fingers = math.huge, math.huge
		for _, piece in hand.Glove:GetChildren() do
			if piece:IsA("Part") and piece.Shape == Enum.PartType.Ball then
				local at = hand.Glove.CFrame:PointToObjectSpace(piece.Position)
				local gap = at.Magnitude - piece.Size.X / 2
				if at.X < 0 then
					thumb = math.min(thumb, gap)
				else
					fingers = math.min(fingers, gap)
				end
			end
		end

		for _, gap in { thumb, fingers } do
			expect(gap).toBeGreaterThan(0.05)
			expect(gap).toBeLessThan(0.15)
		end
	end)
end)

describe("a hand around a handle", function()
	it("has its thumb along it, and the wrist to the elbow", function()
		local thumb = Vector3.new(-1, 0, 0)
		local turned = GlovedHand.turnOf(thumb, Vector3.new(0.4, -1, 1))

		expect(turned.UpVector:FuzzyEq(thumb, 0.001)).toBe(true)
		-- The wrist is at +Z, and as near to the elbow as the handle lets it.
		expect(-turned.LookVector.Y).toBeLessThan(-0.6)
		expect(-turned.LookVector.Z).toBeGreaterThan(0.6)
	end)

	it("is still a hand when the arm lies along the handle", function()
		for _, thumb in { Vector3.xAxis, Vector3.yAxis, Vector3.new(0, 0.6, 0.8) } do
			local turned = GlovedHand.turnOf(thumb, thumb * 2)
			expect(turned.UpVector:FuzzyEq(thumb, 0.001)).toBe(true)
			expect(math.abs(turned.LookVector:Dot(thumb))).toBeLessThan(0.001)
		end
	end)
end)
