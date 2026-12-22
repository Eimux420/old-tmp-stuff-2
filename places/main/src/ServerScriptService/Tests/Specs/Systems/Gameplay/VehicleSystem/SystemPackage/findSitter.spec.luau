--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

type FindSitter = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/findSitter"
))
type PartServerService = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
))

-- Up in the air, away from everything the open place holds.
const SEAT = Vector3.new(4000, 800, 4000)
const REACH = 9
const NEAR = SEAT + Vector3.new(0, 0, 4)

local findSitter: FindSitter
local parts: PartServerService
-- Tables that stand in for the seat and its prompt, as nobody can sit in a seat
-- in a spec.
local seat: any
local prompt: any
-- What a test made, to destroy after it.
local made: { Instance } = {}

local function newModel(rootName: string): (Model, Part)
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = rootName
	root.Position = NEAR
	root.Parent = model
	model.PrimaryPart = root
	table.insert(made, model)
	return model, root
end

-- A table that stands in for a player, as specs cannot make a real one.
local function newPlayer(position: Vector3): (Player, Humanoid)
	local character, root = newModel("HumanoidRootPart")
	root.Position = position
	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = character
	local player = {
		UserId = 1,
		Character = character,
		CharacterRemoving = Instance.new("BindableEvent").Event,
		SetAttribute = function() end,
		GetAttribute = function() end,
	}
	return player :: any, humanoid
end

describe("findSitter", function()
	beforeEach(function()
		-- The part system remembers who carries what.
		jest.resetModules()
		findSitter = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/findSitter"
		)
		parts = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
		)
		seat = { Position = SEAT }
		prompt = { MaxActivationDistance = REACH }
	end)

	afterEach(function()
		for _, instance in made do
			instance:Destroy()
		end
		table.clear(made)
	end)

	it("finds a player who stands at the seat", function()
		local alice, humanoid = newPlayer(NEAR)

		expect(findSitter(alice, seat, prompt)).toBe(humanoid)
	end)

	it("forgives a player who walked on a little since they pressed", function()
		local alice, humanoid = newPlayer(SEAT + Vector3.new(0, 0, REACH + 3))

		expect(findSitter(alice, seat, prompt)).toBe(humanoid)
	end)

	it("finds nobody who is too far away", function()
		local alice = newPlayer(SEAT + Vector3.new(0, 0, REACH + 10))

		expect(findSitter(alice, seat, prompt)).toBeNil()
	end)

	it("finds nobody for a seat that is taken", function()
		local alice = newPlayer(NEAR)
		seat.Occupant = Instance.new("Humanoid")

		expect(findSitter(alice, seat, prompt)).toBeNil()
	end)

	it("finds no player who is dead, sits already, or has no body", function()
		local dead, dying = newPlayer(NEAR)
		dying.Health = 0
		local seated, sitting = newPlayer(NEAR)
		sitting.Sit = true
		local bodiless: any = { UserId = 1 }

		expect(findSitter(dead, seat, prompt)).toBeNil()
		expect(findSitter(seated, seat, prompt)).toBeNil()
		expect(findSitter(bodiless, seat, prompt)).toBeNil()
	end)

	it("finds a player who carries a part only once they put it down", function()
		local alice, humanoid = newPlayer(NEAR)
		local cover, root = newModel("Body")
		local mount = Instance.new("Attachment")
		mount.Name = "Mount"
		mount.Parent = root
		parts:AddPlayer(alice)
		parts:AddPart({ u = "g1", t = "grille_cover", at = "world", c = 100 }, cover)
		table.insert(made, cover.Parent :: Instance)

		parts:PickUp(alice, "g1")
		local withFullHands = findSitter(alice, seat, prompt)
		parts:Drop(alice)
		local withFreeHands = findSitter(alice, seat, prompt)

		expect(withFullHands).toBeNil()
		expect(withFreeHands).toBe(humanoid)
	end)
end)
