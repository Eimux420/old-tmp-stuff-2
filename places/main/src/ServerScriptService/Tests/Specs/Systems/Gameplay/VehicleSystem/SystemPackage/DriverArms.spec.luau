--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BlockBody = require("@game/ServerScriptService/Tests/Fixtures/BlockBody")
const DriverArms = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DriverArms"
)
const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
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

-- Up in the air, away from everything the open place holds
const HERE = CFrame.new(4200, 900, -4000) * CFrame.Angles(0, 1, 0)
-- As Roblox welds a body to its seat
const LYING = CFrame.Angles(-math.pi / 2, 0, 0)
const SITS, ROOT = CFrame.new(0, 0.1, 0) * LYING, CFrame.new(0, -1.5, 0) * LYING

local takeAway: () -> ()
local van: Model
local body: Model
local weld: Weld

-- What Roblox does when somebody sits down
local function sitDown(who: Model, car: Model): Weld
	local seat = car:FindFirstChild(VehicleSharedService.DriverSeat) :: BasePart
	local new = Instance.new("Weld")
	new.Name = "SeatWeld"
	new.Part0 = seat
	new.Part1 = who.PrimaryPart
	new.C0 = SITS
	new.C1 = ROOT
	new.Parent = seat
	return new
end

beforeEach(function()
	takeAway = FinishedModels.put()
	van = buildStandInValko()
	van:PivotTo(HERE)
	van.Parent = workspace
	body = BlockBody.new(HERE)
	body.Parent = workspace
	weld = sitDown(body, van)
end)

afterEach(function()
	body:Destroy()
	van:Destroy()
	takeAway()
end)

local function controls(): { IKControl }
	local list: { IKControl } = {}
	for _, child in (body:FindFirstChildOfClass("Humanoid") :: Humanoid):GetChildren() do
		if child:IsA("IKControl") then
			table.insert(list, child)
		end
	end
	return list
end

-- Where the left hand and the right one go, from the van
local function places(): { Vector3 }
	local list: { Vector3 } = {}
	for _, control in controls() do
		table.insert(list, HERE:PointToObjectSpace((control.Target :: Attachment).WorldPosition))
	end
	return list
end

-- The body's root in the van, once it sits as these arms want it
local function rootOf(arms: DriverArms.DriverArms): CFrame
	local seat = van:FindFirstChild(VehicleSharedService.DriverSeat) :: BasePart
	return HERE:ToObjectSpace(seat.CFrame) * arms.Sits * ROOT:Inverse()
end

local function drive(): DriverArms.DriverArms
	return DriverArms.new(van) :: DriverArms.DriverArms
end

describe("a driver's arms", function()
	it("go from the shoulders to the rim, one on each side", function()
		drive()

		local list = controls()
		expect(#list).toBe(2)
		local block = van.PrimaryPart :: BasePart
		local motor = block:FindFirstChild(WheelRig.SteeringWheel) :: Motor6D
		local middle = HERE:PointToObjectSpace(block.CFrame * motor.C0.Position)
		for number, side in { "Left", "Right" } do
			expect(list[number].ChainRoot).toBe(body:FindFirstChild(`{side}UpperArm`))
			expect(list[number].EndEffector).toBe(body:FindFirstChild(`{side}Hand`))
			local place = places()[number]
			expect((place - middle).Magnitude).toBeCloseTo(0.73, 1)
			expect((place.X - middle.X) * (if side == "Right" then 1 else -1)).toBeGreaterThan(0.6)
		end
	end)

	it("point both elbows to the middle of the car, and not out through the door", function()
		drive()

		for number, control in controls() do
			local elbow = control.Pole :: Attachment
			local way = HERE:PointToObjectSpace(elbow.WorldPosition) - places()[number]
			expect(way.X).toBeGreaterThan(3)
			-- Roblox keeps to one way to bend the arm for this much, and not further down.
			local up = math.deg(math.atan2(way.Y, way.X))
			expect(up).toBeGreaterThan(0)
			expect(up).toBeLessThan(40)
		end
	end)

	it("bring the body forwards until both hands reach", function()
		local root = rootOf(drive())

		for number, out in { -1, 1 } do
			local shoulder = root * Vector3.new(out, 0.6, 0)
			expect((places()[number] - shoulder).Magnitude).toBeLessThan(BlockBody.ArmLength)
		end
		-- It still sits on the seat, which ends 0.7 studs before its middle.
		local seat = van:FindFirstChild(VehicleSharedService.DriverSeat) :: BasePart
		local hips = root * Vector3.new(0, -0.9, 0)
		expect(HERE:PointToObjectSpace(seat.Position).Z - hips.Z).toBeLessThan(1.2)
	end)

	it("leave a body with longer arms further back", function()
		local arms = drive()
		local short = rootOf(arms).Z
		arms:Destroy()
		for _, side in { "Left", "Right" } do
			local wrist = (body:FindFirstChild(`{side}LowerArm`) :: Instance):FindFirstChild(
				`{side}WristRigAttachment`
			) :: Attachment
			wrist.Position -= Vector3.yAxis * 0.4
		end

		expect(rootOf(drive()).Z).toBeGreaterThan(short + 0.3)
	end)

	it("lean the body forwards and not to a side", function()
		local up = rootOf(drive()).UpVector
		expect(up.X).toBeCloseTo(0)
		expect(up.Z).toBeLessThan(-0.15)
		expect(up.Y).toBeGreaterThan(0.95)
	end)

	it("go up on the left and down on the right for a turn to the right", function()
		local arms = drive()
		local before = places()

		-- As WheelRig turns it, with the front wheels all the way over
		local block = van.PrimaryPart :: BasePart
		local motor = block:FindFirstChild(WheelRig.SteeringWheel) :: Motor6D
		motor.Transform = CFrame.Angles(0, 0, math.rad(-150))
		arms:Follow(0)

		expect(places()[1].Y).toBeGreaterThan(before[1].Y + 0.2)
		expect(places()[2].Y).toBeLessThan(before[2].Y - 0.05)
	end)

	it("go to a thing beside the wheel on the right, and back", function()
		local arms = drive()
		local before = places()
		local block = van.PrimaryPart :: BasePart
		local key = block:FindFirstChild("key") :: Motor6D

		arms:Reach({ Motor = key, Out = 0.1, Roll = 0 })
		arms:Follow(1)
		local fingers = HERE:PointToObjectSpace(block.CFrame * key.C0 * Vector3.new(0, 0, 0.1))
		expect(places()[1]:FuzzyEq(before[1], 1e-3)).toBe(true)
		-- The hand is as long as that.
		expect((places()[2] - fingers).Magnitude).toBeCloseTo(0.2, 2)

		arms:Reach(nil)
		arms:Follow(1)
		expect(places()[2]:FuzzyEq(before[2], 1e-3)).toBe(true)
	end)

	it("go to a thing from the wheel, even if nothing has moved yet", function()
		local arms = drive()
		local before = places()
		local block = van.PrimaryPart :: BasePart
		local key = block:FindFirstChild("key") :: Motor6D

		arms:Reach({ Motor = key, Out = 0.1, Roll = 0 })
		arms:Follow(0)

		expect(places()[2]:FuzzyEq(before[2], 1e-3)).toBe(true)
	end)

	it("leave the body as Roblox sat it down when they let go", function()
		local block = van.PrimaryPart :: BasePart
		local pieces = #block:GetChildren()
		local arms = drive()
		-- Where each hand goes, and where both elbows point
		expect(#block:GetChildren()).toBe(pieces + 3)

		arms:Destroy()

		expect(#controls()).toBe(0)
		expect(#block:GetChildren()).toBe(pieces)
		expect(weld.C0:FuzzyEq(SITS, 0.001)).toBe(true)
	end)

	it("know when the driver got up, or came back with a new body", function()
		local arms = drive()
		expect(arms:IsThere()).toBe(true)
		weld:Destroy()
		expect(arms:IsThere()).toBe(false)
		arms:Destroy()

		weld = sitDown(body, van)
		arms = drive()
		expect(arms:IsThere()).toBe(true)
		body:Destroy()
		expect(arms:IsThere()).toBe(false)
		arms:Destroy()
	end)
end)

describe("DriverArms.new", function()
	it("waits for a driver, and for all of their arms", function()
		(body:FindFirstChild("RightHand") :: Instance):Destroy()
		expect(DriverArms.new(van)).toBeNil()
		expect(#controls()).toBe(0)

		weld:Destroy()
		expect(DriverArms.new(van)).toBeNil()
	end)

	it("leaves a body alone whose steering wheel stands still", function()
		local kettu = buildStandInKettu()
		kettu.Parent = workspace
		weld:Destroy()
		weld = sitDown(body, kettu)

		expect(DriverArms.new(kettu)).toBeNil()

		expect(#controls()).toBe(0)
		expect(weld.C0:FuzzyEq(SITS, 0.001)).toBe(true)
		kettu:Destroy()
	end)
end)
