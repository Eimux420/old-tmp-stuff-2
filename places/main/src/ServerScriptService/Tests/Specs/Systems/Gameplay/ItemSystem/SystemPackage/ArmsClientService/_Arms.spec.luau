--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Arms = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ArmsClientService/_Arms"
)

-- Up in the air, away from everything the open place holds
const HERE = CFrame.new(4200, 900, -4000)
const HELD = CFrame.new(0, -0.5, -2)
const PIECES = {
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
}

local character: Model
local body: Part
local thing: Model
local root: Part
local weld: Weld

local function newPart(parent: Instance, name: string, at: CFrame): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.one
	part.CFrame = at
	part.Parent = parent
	return part
end

-- What the server does when somebody takes a thing
local function join(to: BasePart): Weld
	local new = Instance.new("Weld")
	new.Name = "Held"
	new.Part0 = to
	new.Part1 = root
	new.C0 = HELD
	new.Parent = root
	return new
end

beforeEach(function()
	character = Instance.new("Model")
	body = newPart(character, "HumanoidRootPart", HERE)
	character.PrimaryPart = body
	for _, name in PIECES do
		newPart(character, name, HERE)
	end
	Instance.new("Humanoid").Parent = character
	character.Parent = workspace

	thing = Instance.new("Model")
	root = newPart(thing, "Root", HERE * HELD)
	thing.PrimaryPart = root
	thing.Parent = workspace
	weld = join(body)
end)

afterEach(function()
	character:Destroy()
	thing:Destroy()
end)

local function controls(): { IKControl }
	local list: { IKControl } = {}
	for _, child in (character:FindFirstChildOfClass("Humanoid") :: Humanoid):GetChildren() do
		if child:IsA("IKControl") then
			table.insert(list, child)
		end
	end
	return list
end

local function placeOf(side: string): CFrame
	return (root:FindFirstChild(`{side}HandPlace`) :: Attachment).CFrame
end

describe("arms that hold a thing", function()
	it("move from the shoulder to the hand, one on each side", function()
		local arms = Arms.new(character, thing) :: Arms.Arms

		local list = controls()
		expect(#list).toBe(2)
		for number, side in { "Left", "Right" } do
			expect(list[number].ChainRoot).toBe(character:FindFirstChild(`{side}UpperArm`))
			expect(list[number].EndEffector).toBe(character:FindFirstChild(`{side}Hand`))
			-- A place on the thing, so that the hand goes where the thing goes
			expect((list[number].Target :: Instance).Parent).toBe(root)
		end
		arms:Destroy()
	end)

	it("leave only the server's weld behind when they let go", function()
		local arms = Arms.new(character, thing) :: Arms.Arms

		arms:Destroy()

		expect(#controls()).toBe(0)
		expect(root:GetChildren()).toEqual({ weld })
	end)

	it("wait for a body that isn't all there yet", function()
		(character:FindFirstChild("RightHand") :: Instance):Destroy()

		expect(Arms.new(character, thing)).toBeNil()
		expect(#controls()).toBe(0)
	end)

	it("wait for the thing to be fast to this body", function()
		weld:Destroy()
		expect(Arms.new(character, thing)).toBeNil()

		local car = newPart(workspace, "Car", HERE)
		weld = join(car)
		expect(Arms.new(character, thing)).toBeNil()
		car:Destroy()
	end)

	it("find the same places while the thing is still on its way", function()
		local arms = Arms.new(character, thing) :: Arms.Arms
		local left, right = placeOf("Left"), placeOf("Right")
		arms:Destroy()

		root.CFrame = HERE * CFrame.new(3, -2, 5) * CFrame.Angles(0.3, 1, 0)
		arms = Arms.new(character, thing) :: Arms.Arms

		expect(placeOf("Left"):FuzzyEq(left, 0.01)).toBe(true)
		expect(placeOf("Right"):FuzzyEq(right, 0.01)).toBe(true)
		arms:Destroy()
	end)

	it("know when the thing got another look, or the player another body", function()
		local arms = Arms.new(character, thing) :: Arms.Arms
		expect(arms:Holds(character, thing)).toBe(true)

		local other = Instance.new("Model")
		expect(arms:Holds(other, thing)).toBe(false)
		expect(arms:Holds(character, other)).toBe(false)
		other:Destroy()

		weld:Destroy()
		weld = join(body)
		expect(arms:Holds(character, thing)).toBe(false)
		arms:Destroy()
	end)
end)
