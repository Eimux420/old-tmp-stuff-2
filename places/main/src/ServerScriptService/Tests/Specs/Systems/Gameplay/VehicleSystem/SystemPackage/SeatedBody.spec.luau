--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SeatedBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/SeatedBody"
)

-- Far above anything else in the place
const PLACE = Vector3.new(0, 100, 0)
-- Studs to the side, where somebody stands who got out
const BESIDE = Vector3.new(5.5, 0, 0)

local folder: Folder
local car: Model
local hull: Part
local character: Model
local chest: Part
local hat: Part

local function add(size: Vector3, parent: Instance): Part
	local new = Instance.new("Part")
	new.Anchored = true
	new.Size = size
	new.Position = PLACE
	new.Parent = parent
	return new
end

describe("SeatedBody", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		folder.Parent = workspace
		car = Instance.new("Model")
		car.Parent = folder
		hull = add(Vector3.new(5.4, 2, 14), car)
		character = Instance.new("Model")
		character.Parent = folder
		chest = add(Vector3.new(2, 2, 1), character)
		hat = add(Vector3.one, character)
		hat.Massless = true
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it("weighs nothing in the seat, and gets its own weight back", function()
		local body = SeatedBody.new(character, car)

		expect({ chest.Massless, hat.Massless }).toEqual({ true, true })

		body:GetUp()

		expect({ chest.Massless, hat.Massless }).toEqual({ false, true })
	end)

	it("goes through the car after it gets up, until the car lets go of it", function()
		local body = SeatedBody.new(character, car)
		body:GetUp()

		expect(hull:CanCollideWith(chest)).toBe(false)

		body:Destroy()

		expect(hull:CanCollideWith(chest)).toBe(true)
	end)

	it("treats what the player takes in hand later the same way", function()
		local body = SeatedBody.new(character, car)
		local tool = add(Vector3.one, character)
		task.wait()

		expect(tool.Massless).toBe(true)
		expect(hull:CanCollideWith(tool)).toBe(false)

		body:GetUp()

		expect(tool.Massless).toBe(false)
	end)

	it("is inside the car until no part of it is", function()
		local body = SeatedBody.new(character, car)

		expect(body:IsInside()).toBe(true)

		chest.Position = PLACE + BESIDE

		expect(body:IsInside()).toBe(true)

		hat.Position = PLACE + BESIDE

		expect(body:IsInside()).toBe(false)
	end)

	it("finds the car solid on a device where it is out already", function()
		-- Two, for somebody who got in again before the first ride let go
		SeatedBody.new(character, car):GetUp()
		SeatedBody.new(character, car):GetUp()

		SeatedBody.makeSolid(character)

		expect(hull:CanCollideWith(chest)).toBe(true)
	end)
end)
