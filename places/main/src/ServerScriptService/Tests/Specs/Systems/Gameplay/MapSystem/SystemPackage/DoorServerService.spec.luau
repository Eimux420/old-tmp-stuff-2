--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorServerService"
))
type UseServerService = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))

-- Up in the air, away from everything the open place holds.
const PLACE = CFrame.new(-4000, 900, -4000) * CFrame.Angles(0, -0.4, 0)
const SIZE = Vector3.new(4.8, 7.4, 0.3)
-- Longer than a door needs before it takes the next press.
const A_WHILE = 1

local service: Service
local useServerService: UseServerService
local made: { Instance } = {}

beforeEach(function()
	-- Both services remember their doors and uses.
	jest.resetModules()
	service = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/DoorServerService"
	)
	useServerService = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
end)

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newPart(name: string, place: CFrame, size: Vector3, isAnchored: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = isAnchored
	part.Size = size
	part.CFrame = place
	part.Parent = workspace
	table.insert(made, part)
	return part
end

local function newLeaf(across: number, hingeSide: number): Part
	local leaf = newPart("Leaf", PLACE * CFrame.new(across, 0, 0), SIZE, true)
	local hinge = Instance.new("Attachment")
	hinge.Name = "Hinge"
	hinge.Position = Vector3.new(hingeSide * SIZE.X / 2, 0, 0)
	hinge.Parent = leaf
	return leaf
end

local function addDoor(): Part
	local leaf = newLeaf(0, 1)
	service:Add({ Id = "door", Leaves = { leaf } })
	return leaf
end

-- A table that stands in for a player, as specs cannot make a real one. They
-- stand 4 studs before the door, or behind it.
local function newPlayer(isBehind: boolean?): Player
	local character = Instance.new("Model")
	local way = if isBehind then 4 else -4
	local root = newPart("HumanoidRootPart", PLACE * CFrame.new(0, 0, way), Vector3.one, true)
	root.Parent = character
	character.PrimaryPart = root
	Instance.new("Humanoid").Parent = character
	character.Parent = workspace
	table.insert(made, character)
	return {
		Character = character,
		SetAttribute = function() end,
	} :: any
end

local function press(player: Player, id: string?)
	useServerService:Interact(player, id or "door")
end

-- How far a leaf's middle stands out to the back.
local function standsOut(leaf: BasePart): number
	return PLACE:PointToObjectSpace(leaf.Position).Z
end

describe("DoorServerService", function()
	it("opens away from whoever presses the button, and shuts again", function()
		local leaf = addDoor()
		local player = newPlayer()

		press(player)
		expect(service:IsOpen("door")).toBe(true)
		expect(standsOut(leaf)).toBeGreaterThan(2)
		expect(leaf.CanCollide).toBe(false)
		expect(leaf:GetAttribute("UseText")).toBe("Close")

		service:Update(A_WHILE)
		press(player)
		expect(service:IsOpen("door")).toBe(false)
		expect(standsOut(leaf)).toBeCloseTo(0)
		expect(leaf.CanCollide).toBe(true)
		expect(leaf:GetAttribute("UseText")).toBe("Open")

		service:Update(A_WHILE)
		press(newPlayer(true))
		expect(standsOut(leaf)).toBeLessThan(-2)
	end)

	it("opens for a player with a wheel in both hands", function()
		addDoor()
		local player = newPlayer()
		useServerService:SetHands(player, 11)

		press(player)

		expect(service:IsOpen("door")).toBe(true)
	end)

	it("opens both leaves of a gate, whichever one is used", function()
		local left, right = newLeaf(SIZE.X / 2, 1), newLeaf(-SIZE.X / 2, -1)
		service:Add({ Id = "gate", Leaves = { left, right } })

		press(newPlayer(), "gate/2")

		expect(standsOut(left)).toBeGreaterThan(2)
		expect(standsOut(right)).toBeGreaterThan(2)
		-- The way between them is free.
		expect((left.Position - right.Position).Magnitude).toBeGreaterThan(2 * SIZE.X)
	end)

	it("shuts only once nobody is in the doorway", function()
		addDoor()
		local player = newPlayer()
		press(player)
		service:Update(A_WHILE)
		local friend = newPart("Friend", PLACE, Vector3.new(2, 5, 1), false)

		press(player)
		service:Update(A_WHILE)
		expect(service:IsOpen("door")).toBe(true)

		friend:Destroy()
		service:Update(0.2)
		expect(service:IsOpen("door")).toBe(false)
	end)

	it("shuts by itself 10 seconds after the last one went through", function()
		addDoor()
		press(newPlayer())
		service:Update(9)
		local friend = newPart("Friend", PLACE, Vector3.new(2, 5, 1), false)
		service:Update(9)
		friend:Destroy()

		service:Update(9)
		expect(service:IsOpen("door")).toBe(true)
		service:Update(1)
		expect(service:IsOpen("door")).toBe(false)
	end)

	it("can stay open longer", function()
		service:Add({ Id = "door", Leaves = { newLeaf(0, 1) }, ShutAfter = 15 })
		press(newPlayer())
		service:Update(14)
		expect(service:IsOpen("door")).toBe(true)
		service:Update(1)
		expect(service:IsOpen("door")).toBe(false)
	end)

	it("doesn't shut for a second player who wanted to open it too", function()
		addDoor()
		press(newPlayer())
		service:Update(0.2)
		press(newPlayer())
		expect(service:IsOpen("door")).toBe(true)
	end)

	it("tells who opened it, and that nobody shut it", function()
		local moved: { { Id: string, IsOpen: boolean, Player: Player? } } = {}
		service.Moved:Connect(function(id: string, isOpen: boolean, by: Player?)
			table.insert(moved, { Id = id, IsOpen = isOpen, Player = by })
		end)
		addDoor()
		local player = newPlayer()

		press(player)
		service:Update(10)

		expect(#moved).toBe(2)
		expect(moved[1]).toEqual({ Id = "door", IsOpen = true, Player = player })
		expect(moved[2]).toEqual({ Id = "door", IsOpen = false })
	end)

	it("makes room for a new door when the old one is destroyed", function()
		local leaf = addDoor()
		press(newPlayer())

		leaf:Destroy()

		expect(service:IsOpen("door")).toBe(false)
		addDoor()
		task.wait()
		service:Update(A_WHILE)
		press(newPlayer())
		expect(service:IsOpen("door")).toBe(true)
		expect(function()
			addDoor()
		end).toThrow("already a door called door")
	end)
end)
