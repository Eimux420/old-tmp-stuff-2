--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FriendBodies = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/FriendBodies"
)

local car: Model
local hull: Part
local character: Model
local chest: Part

local function add(parent: Instance): Part
	local new = Instance.new("Part")
	new.Parent = parent
	return new
end

local function getPairs(): { NoCollisionConstraint }
	local found: { NoCollisionConstraint } = {}
	for _, item in character:GetDescendants() do
		if item:IsA("NoCollisionConstraint") then
			table.insert(found, item)
		end
	end
	return found
end

describe("FriendBodies", function()
	beforeEach(function()
		car = Instance.new("Model")
		hull = add(car)
		-- A dial or a lamp, which nobody bumps into
		add(car).CanCollide = false
		character = Instance.new("Model")
		chest = add(character)
	end)

	afterEach(function()
		car:Destroy()
		character:Destroy()
	end)

	it("lets a friend's body go through the car, and it is solid again after", function()
		local friends = FriendBodies.new(car)
		friends:Add(character)
		friends:Add(character)

		local pairsNow = getPairs()
		expect(#pairsNow).toBe(1)
		expect(pairsNow[1].Part0).toBe(hull)
		expect(pairsNow[1].Part1).toBe(chest)

		friends:Destroy()
		expect(#getPairs()).toBe(0)
	end)
end)
