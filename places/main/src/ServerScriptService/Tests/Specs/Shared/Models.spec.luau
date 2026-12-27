--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Models = require("@game/ServerScriptService/Modules/Shared/Models")

const FINISHED = "spec_stove"
const MISSING = "spec_sofa"

local function plain(): Model
	return Models.block(Vector3.new(2, 4, 6), Color3.new(1, 0, 0))
end

describe("Models", function()
	local folder: Instance
	local isOurs = false
	local finished: Model

	beforeEach(function()
		local existing = ReplicatedStorage:FindFirstChild("Models")
		isOurs = existing == nil
		folder = existing or Instance.new("Folder")
		folder.Name = "Models"
		folder.Parent = ReplicatedStorage

		finished = Instance.new("Model")
		finished.Name = FINISHED
		local door = Instance.new("Part")
		door.Name = "Door"
		door.Parent = finished
		finished.Parent = folder
	end)

	afterEach(function()
		finished:Destroy()
		if isOurs then
			folder:Destroy()
		end
	end)

	it("hands out the finished model", function()
		local model = Models:Get(FINISHED, plain)

		expect(model.Name).toBe(FINISHED)
		expect(model:FindFirstChild("Door")).never.toBeNil()
	end)

	it("hands out a new one every time, and keeps its own", function()
		local first = Models:Get(FINISHED, plain)
		local second = Models:Get(FINISHED, plain)
		first:ClearAllChildren()

		expect(second:FindFirstChild("Door")).never.toBeNil()
		expect(finished:FindFirstChild("Door")).never.toBeNil()
		expect(first.Parent).toBeNil()
	end)

	it("hands out plain blocks under the same name while a model is missing", function()
		local model = Models:Get(MISSING, plain)

		expect(model.Name).toBe(MISSING)
		expect(model:FindFirstChild("Block")).never.toBeNil()
	end)

	it("knows which models are finished", function()
		expect(Models:Has(FINISHED)).toBe(true)
		expect(Models:Has(MISSING)).toBe(false)
	end)
end)

describe("Models.block", function()
	it("stands on the point it is put on", function()
		local model = plain()
		model:PivotTo(CFrame.new(10, 5, 0))

		local place, size = model:GetBoundingBox()

		expect(size).toEqual(Vector3.new(2, 4, 6))
		expect(place.Position).toEqual(Vector3.new(10, 7, 0))
	end)

	it("can have its middle somewhere else", function()
		local model = Models.block(Vector3.one, Color3.new(), Vector3.new(0, 0, -3))
		model:PivotTo(CFrame.new(1, 1, 1))

		expect((model:GetBoundingBox()).Position).toEqual(Vector3.new(1, 1, -2))
	end)
end)
