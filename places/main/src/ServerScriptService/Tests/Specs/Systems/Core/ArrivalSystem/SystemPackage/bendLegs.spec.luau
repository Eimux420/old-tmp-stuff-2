--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BlockBody = require("@game/ServerScriptService/Tests/Fixtures/BlockBody")
const bendLegs =
	require("@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/bendLegs")

-- Up in the air, away from everything the open place holds
const HERE = CFrame.new(4300, 900, -4000)
-- The way that Roblox lets a body sit
const SITTING = "rbxassetid://2506281703"

local body: Model

local function add(class: string, name: string, parent: Instance): Instance
	local new = Instance.new(class)
	new.Name = name
	new.Parent = parent
	return new
end

beforeEach(function()
	body = BlockBody.new(HERE)
	body.Parent = workspace
	add("Animator", "Animator", body:FindFirstChildOfClass("Humanoid") :: Humanoid)
	-- As Roblox puts its script into every body, with the animations in it
	local poses = add("StringValue", "sit", add("Folder", "Animate", body))
	local sitting = add("Animation", "SitAnim", poses) :: Animation
	sitting.AnimationId = SITTING
end)

afterEach(function()
	body:Destroy()
end)

describe("bendLegs", function()
	it("plays the body's own sitting animation, over the way it stands", function()
		local track = bendLegs(body) :: AnimationTrack

		expect((track.Animation :: Animation).AnimationId).toBe(SITTING)
		expect(track.IsPlaying).toBe(true)
		expect(track.Looped).toBe(true)
		expect(track.Priority).toBe(Enum.AnimationPriority.Idle)
		track:Destroy()
	end)

	it("leaves a body alone that has no animations", function()
		(body:FindFirstChild("Animate") :: Instance):Destroy()
		expect(bendLegs(body)).toBeNil()
	end)
end)
