--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const SeasonThings = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonThings"
)

const Tags = SeasonSharedService.Tags

local ice: Part
local spruce: Model

local function isInWorld(thing: Instance): boolean
	return thing:IsDescendantOf(workspace)
end

describe("SeasonThings", function()
	beforeEach(function()
		ice = Instance.new("Part")
		ice:AddTag(Tags.Winter.Things)
		ice.Parent = workspace

		spruce = Instance.new("Model")
		local trunk = Instance.new("Part")
		trunk.Anchored = true
		trunk.Position = Vector3.new(7, 8, 9)
		trunk.Parent = spruce
		spruce.PrimaryPart = trunk
		spruce:AddTag(Tags.Summer.Far)
		spruce.Parent = workspace
	end)

	afterEach(function()
		SeasonThings.show("Winter")
		SeasonThings.forget(ice)
		SeasonThings.forget(spruce)
		ice:Destroy()
		spruce:Destroy()
	end)

	it("takes the winter's things out of the world in summer and brings them back", function()
		SeasonThings.show("Summer")
		expect(isInWorld(ice)).toBe(false)

		SeasonThings.show("Winter")
		expect(ice.Parent).toBe(workspace)
	end)

	it("moves far things away and back to the same place", function()
		SeasonThings.show("Winter")
		expect(isInWorld(spruce)).toBe(true)
		expect(spruce:GetPivot().Z).toBeGreaterThan(10000)

		SeasonThings.show("Summer")
		expect(spruce:GetPivot().Position:FuzzyEq(Vector3.new(7, 8, 9), 0.01)).toBe(true)
	end)

	it("changes nothing when it shows the same season again", function()
		SeasonThings.show("Winter")
		SeasonThings.show("Winter")
		SeasonThings.show("Summer")

		expect(spruce:GetPivot().Position:FuzzyEq(Vector3.new(7, 8, 9), 0.01)).toBe(true)
	end)

	it("counts the season's things that leave the world", function()
		local before = SeasonThings.show("Winter")
		local snowbank = ice:Clone()
		snowbank.Parent = workspace

		expect(SeasonThings.show("Winter")).toBe(before + 1)

		snowbank:Destroy()
	end)
end)
