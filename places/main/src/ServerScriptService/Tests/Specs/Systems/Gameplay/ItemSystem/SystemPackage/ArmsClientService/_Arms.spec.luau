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
const PIECES = {
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
}

local character: Model
local thing: Model

local function newPart(parent: Instance, name: string, at: CFrame): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = Vector3.one
	part.CFrame = at
	part.Parent = parent
	return part
end

beforeEach(function()
	character = Instance.new("Model")
	character.PrimaryPart = newPart(character, "HumanoidRootPart", HERE)
	for _, name in PIECES do
		newPart(character, name, HERE)
	end
	Instance.new("Humanoid").Parent = character
	character.Parent = workspace

	thing = Instance.new("Model")
	thing.PrimaryPart = newPart(thing, "Root", HERE * CFrame.new(0, -0.5, -2))
	thing.Parent = workspace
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

describe("arms that hold a thing", function()
	it("move from the shoulder to the hand, one on each side", function()
		local arms = Arms.new(character, thing) :: Arms.Arms

		local list = controls()
		expect(#list).toBe(2)
		for number, side in { "Left", "Right" } do
			expect(list[number].ChainRoot).toBe(character:FindFirstChild(`{side}UpperArm`))
			expect(list[number].EndEffector).toBe(character:FindFirstChild(`{side}Hand`))
			-- A place on the thing, so that the hand goes where the thing goes
			expect((list[number].Target :: Instance).Parent).toBe(thing.PrimaryPart)
		end
		arms:Destroy()
	end)

	it("leave nothing behind when they let go", function()
		local arms = Arms.new(character, thing) :: Arms.Arms

		arms:Destroy()

		expect(#controls()).toBe(0)
		expect(#(thing.PrimaryPart :: BasePart):GetChildren()).toBe(0)
	end)

	it("wait for a body that isn't all there yet", function()
		(character:FindFirstChild("RightHand") :: Instance):Destroy()

		expect(Arms.new(character, thing)).toBeNil()
		expect(#controls()).toBe(0)
	end)

	it("know when the thing got another look, or the player another body", function()
		local arms = Arms.new(character, thing) :: Arms.Arms
		expect(arms:Holds(character, thing)).toBe(true)

		local other = Instance.new("Model")
		expect(arms:Holds(other, thing)).toBe(false)
		expect(arms:Holds(character, other)).toBe(false)
		other:Destroy()

		thing.PrimaryPart = newPart(thing, "NewRoot", HERE * CFrame.new(0, -0.5, -2))
		expect(arms:Holds(character, thing)).toBe(false)
		arms:Destroy()
	end)
end)
