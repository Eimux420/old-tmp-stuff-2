--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const SteeringHands = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/SteeringHands"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const WheelRig = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/WheelRig"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

const EYES = VehicleCatalog.Valko.EyePoint
const COLOUR = Color3.new(1, 0, 0)
-- Half of the 75 degrees that the driver sees from the top to the bottom
const EDGE = math.tan(math.rad(75 / 2))
-- Up in the air, away from everything the open place holds
const HERE = CFrame.new(4200, 900, -4000) * CFrame.Angles(0, 1, 0)

local takeAway: () -> ()
local van: Model
local motor: Motor6D
local hands: SteeringHands.SteeringHands

beforeEach(function()
	takeAway = FinishedModels.put()
	van = buildStandInValko()
	van:PivotTo(HERE)
	van.Parent = workspace
	motor = (van.PrimaryPart :: BasePart):FindFirstChild(WheelRig.SteeringWheel) :: Motor6D
	hands = SteeringHands.new(van, EYES, COLOUR) :: SteeringHands.SteeringHands
end)

afterEach(function()
	hands:Destroy()
	van:Destroy()
	takeAway()
end)

-- The gloves that are in the world now, first the left one
local function gloves(): { BasePart }
	local list: { BasePart } = {}
	for _, child in workspace:GetChildren() do
		if child.Name == "Gloved hand" then
			table.insert(list, child:FindFirstChild("Glove") :: BasePart)
		end
	end
	table.sort(list, function(one: BasePart, other: BasePart): boolean
		return HERE:PointToObjectSpace(one.Position).X < HERE:PointToObjectSpace(other.Position).X
	end)
	return list
end

-- How low a place is in the driver's picture, as they look ahead: 0 is its middle and 1
-- its lower edge.
local function lowness(place: Vector3): number
	local seen = (HERE * CFrame.new(EYES)):PointToObjectSpace(place)
	return seen.Y / seen.Z / EDGE
end

-- The highest that any piece of this glove is in the picture
local function topOf(glove: BasePart): number
	local top = math.huge
	for _, piece in glove:GetChildren() do
		if piece:IsA("BasePart") then
			top = math.min(top, lowness(piece.Position + Vector3.yAxis * 0.05))
		end
	end
	return top
end

describe("SteeringHands.angleOf", function()
	it("has a hand on each side of the top", function()
		expect(math.deg(SteeringHands.angleOf("Left", 0))).toBeCloseTo(-45)
		expect(math.deg(SteeringHands.angleOf("Right", 0))).toBeCloseTo(45)
	end)

	it("goes along with the wheel", function()
		expect(math.deg(SteeringHands.angleOf("Left", math.rad(10)))).toBeCloseTo(-35)
		expect(math.deg(SteeringHands.angleOf("Right", math.rad(10)))).toBeCloseTo(55)
	end)

	it("keeps each hand on its own half, however far the wheel is turned", function()
		for turned = -150, 150, 5 do
			local left = math.deg(SteeringHands.angleOf("Left", math.rad(turned)))
			local right = math.deg(SteeringHands.angleOf("Right", math.rad(turned)))
			expect(left).toBeGreaterThan(-91)
			expect(left).toBeLessThan(-30)
			expect(right).toBeGreaterThan(30)
			expect(right).toBeLessThan(91)
		end
	end)
end)

describe("the hands of the van's driver", function()
	it("are on the rim, and only while they are shown", function()
		expect(#gloves()).toBe(0)
		hands:Show(true)

		local middle = (van.PrimaryPart :: BasePart).CFrame * motor.C0.Position
		expect(#gloves()).toBe(2)
		for _, glove in gloves() do
			expect((glove.Position - middle).Magnitude).toBeCloseTo(0.73, 1)
		end

		hands:Show(false)
		expect(#gloves()).toBe(0)
	end)

	it("are in view for a driver who looks ahead, and leave the dials free", function()
		hands:Show(true)

		local dials = van:FindFirstChild("Gauges") :: BasePart
		local edge = lowness(dials.CFrame * Vector3.new(0, -dials.Size.Y / 2, 0))
		for _, glove in gloves() do
			expect(topOf(glove)).toBeLessThan(0.95)
			expect(topOf(glove)).toBeGreaterThan(edge - 0.02)
		end
	end)

	it("go up on the left and down on the right for a turn to the right", function()
		hands:Show(true)
		local left, right = gloves()[1].Position.Y, gloves()[2].Position.Y

		-- As WheelRig turns it, with the front wheels all the way over
		motor.Transform = CFrame.Angles(0, 0, math.rad(-150))
		hands:Follow()

		expect(gloves()[1].Position.Y).toBeGreaterThan(left + 0.03)
		expect(gloves()[2].Position.Y).toBeLessThan(right - 0.2)
	end)

	it("have the back of the hand to the driver's eyes and the thumbs to the top", function()
		hands:Show(true)
		for number, glove in gloves() do
			local out = if number == 2 then 1 else -1
			local back = glove.CFrame.RightVector * out
			expect(back:Dot(HERE.UpVector)).toBeGreaterThan(0.3)
			local thumb = HERE:VectorToObjectSpace(glove.CFrame.UpVector)
			expect(thumb.X * out).toBeLessThan(-0.5)
		end
	end)
end)

describe("SteeringHands.new", function()
	it("gives none to a car whose steering wheel stands still", function()
		local kettu = buildStandInKettu()
		expect(SteeringHands.new(kettu, EYES, COLOUR)).toBeNil()
		kettu:Destroy()
	end)
end)
