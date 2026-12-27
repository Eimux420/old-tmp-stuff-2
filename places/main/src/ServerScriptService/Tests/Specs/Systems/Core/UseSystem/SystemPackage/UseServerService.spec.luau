--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")

type Service = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
))
type Permissions = typeof(require("@game/ServerScriptService/Modules/Utilities/Permissions"))

-- Up in the air, away from everything the open place holds.
const DOOR = Vector3.new(4000, 800, 4000)

local service: Service
local permissions: Permissions
-- What a test made, to destroy after it.
local made: { Instance } = {}
-- Who used the door, in order.
local used: { Player } = {}

beforeEach(function()
	-- The service remembers its uses and players, and the numbers of the game.
	jest.resetModules()
	service = require(
		"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
	)
	permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/Implementation/_UseSetup"):Init()
	used = {}
end)

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newPart(name: string, position: Vector3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.one
	part.Anchored = true
	part.Position = position
	part.Parent = parent
	table.insert(made, part)
	return part
end

local function addDoor(withFullHands: boolean?, farmId: string?): Part
	local door = newPart("Door", DOOR, workspace)
	service:Add({
		Id = "door",
		At = door,
		Text = "Open",
		WithFullHands = withFullHands,
		FarmId = farmId,
		OnUse = function(player)
			table.insert(used, player)
		end,
	})
	return door
end

-- A table that stands in for a player, as specs cannot make a real one. They
-- stand this many studs from the door.
local function newPlayer(distance: number): Player
	local character = Instance.new("Model")
	local root = newPart("HumanoidRootPart", DOOR + Vector3.new(distance, 0, 0), character)
	character.PrimaryPart = root
	Instance.new("Humanoid").Parent = character
	character.Parent = workspace
	table.insert(made, character)
	local attributes = Instance.new("Folder")
	return {
		Character = character,
		SetAttribute = function(_self: any, name: string, value: any)
			attributes:SetAttribute(name, value)
		end,
		GetAttribute = function(_self: any, name: string): any
			return attributes:GetAttribute(name)
		end,
	} :: any
end

local function humanoidOf(player: Player): Humanoid
	return (player.Character :: any).Humanoid
end

describe("UseServerService:Interact", function()
	it("does what the button says for a player who is near", function()
		addDoor()
		local player = newPlayer(9)

		service:Interact(player, "door")

		expect(used).toEqual({ player })
	end)

	it("does nothing for a player who has fainted, until they wake up", function()
		addDoor(true)
		local player = newPlayer(3)
		service:SetHands(player, 10)

		service:SetState(player, "Survival", "Down")
		service:Interact(player, "door")
		expect(used).toEqual({})

		service:SetState(player, "Survival", nil)
		service:Interact(player, "door")
		expect(used).toEqual({ player })
	end)

	it("drops a use that is not there, or no longer", function()
		local door = addDoor()
		local player = newPlayer(3)

		service:Interact(player, "window")
		door.Parent = nil
		service:Interact(player, "door")
		door.Parent = workspace
		service:Remove("door")
		service:Interact(player, "door")

		expect(used).toEqual({})
		expect(door:HasTag("Use")).toBe(false)
	end)

	it("takes the same id again once the first thing is destroyed", function()
		addDoor():Destroy()
		addDoor()
		-- Roblox tells of the first one only now. The new one stays.
		task.wait()
		service:Interact(newPlayer(3), "door")
		expect(#used).toBe(1)

		expect(function()
			addDoor()
		end).toThrow("already a use called door")
	end)

	it("drops a player who is too far away", function()
		addDoor()
		service:Interact(newPlayer(10.6), "door")
		expect(used).toEqual({})
	end)

	it("counts from the nearest side of something big", function()
		local gate = addDoor()
		gate.Size = Vector3.new(0.4, 14, 8)
		-- Its middle is far up and far to the side.
		gate.Position = DOOR + Vector3.new(0, 4, 3.5)
		local near, far = newPlayer(10), newPlayer(10.6)

		service:Interact(near, "door")
		service:Interact(far, "door")

		expect(used).toEqual({ near })
	end)

	it("reaches everything that stands on one counter from the same place", function()
		local counter = newPart("Counter", DOOR, workspace)
		counter.Size = Vector3.new(3, 3, 16)
		for _, side in { -6, 6 } do
			service:Add({
				Id = `goods{side}`,
				At = newPart("Goods", DOOR + Vector3.new(-1, 2, side), counter),
				Text = "Buy",
				StandsOn = counter,
				OnUse = function(player)
					table.insert(used, player)
				end,
			})
		end
		-- At one end of the counter, and 10 and 10.6 studs before its front
		local near, far = newPlayer(11.4), newPlayer(12.1)
		for _, player in { near, far } do
			(player.Character :: any).HumanoidRootPart.Position += Vector3.zAxis * 6
			service:Interact(player, "goods-6")
			service:Interact(player, "goods6")
		end

		expect(used).toEqual({ near, near })
	end)

	it("knows a use with a longer reach", function()
		service:Add({
			Id = "board",
			At = newPart("Board", DOOR, workspace),
			Text = "Read",
			Reach = 16,
			OnUse = function(player)
				table.insert(used, player)
			end,
		})
		local near, far = newPlayer(18), newPlayer(20)

		service:Interact(near, "board")
		service:Interact(far, "board")

		expect(used).toEqual({ near })
	end)

	it("drops a player who is knocked out or sits", function()
		addDoor(true)
		local dead, sitting = newPlayer(3), newPlayer(3)
		humanoidOf(dead).Health = 0
		humanoidOf(sitting).Sit = true

		service:Interact(dead, "door")
		service:Interact(sitting, "door")

		expect(used).toEqual({})
	end)

	it("needs a use that works with full hands from a player who carries", function()
		addDoor()
		local player = newPlayer(3)

		service:SetHands(player, 11)
		service:Interact(player, "door")
		expect(used).toEqual({})

		service:SetHands(player, nil)
		service:Interact(player, "door")
		expect(used).toEqual({ player })
	end)

	it("opens a door for a player with full hands", function()
		addDoor(true)
		local player = newPlayer(3)

		service:SetHands(player, 11)
		service:Interact(player, "door")

		expect(used).toEqual({ player })
	end)

	it("asks whether the player may use what is on this farm", function()
		addDoor(false, "farm1")
		local asked: { string } = {}
		permissions:SetRule(function(_player, action, farmId)
			table.insert(asked, `{action} {farmId}`)
			return false
		end)

		service:Interact(newPlayer(3), "door")

		expect(asked).toEqual({ "Use farm1" })
		expect(used).toEqual({})
	end)
end)

describe("UseServerService:Add", function()
	it("shows a device what the button says", function()
		local door = addDoor(true)

		expect(door:HasTag("Use")).toBe(true)
		expect(door:GetAttribute("UseId")).toBe("door")
		expect(door:GetAttribute("UseText")).toBe("Open")
		expect(door:GetAttribute("UseWithFullHands")).toBe(true)

		-- A tap is enough.
		expect(door:GetAttribute("UseHold")).toBeNil()

		service:SetText("door", "Close", "It is cold")
		expect(door:GetAttribute("UseText")).toBe("Close")
		expect(door:GetAttribute("UseNote")).toBe("It is cold")
	end)

	it("tells a device how long the button has to be held, and how much counts for it", function()
		local jack = newPart("Jack", DOOR, workspace)

		service:Add({
			Id = "jack",
			At = jack,
			Text = "Lower",
			Hold = 3,
			Weight = -0.5,
			OnUse = function() end,
		})

		expect(jack:GetAttribute("UseHold")).toBe(3)
		expect(jack:GetAttribute("UseWeight")).toBe(-0.5)
	end)

	it("wants a thing to be in the block that it stands on", function()
		local counter = newPart("Counter", DOOR, workspace)

		expect(function()
			service:Add({
				Id = "pie",
				At = newPart("Pie", DOOR, workspace),
				Text = "Buy",
				StandsOn = counter,
				OnUse = function() end,
			})
		end).toThrow("not in the block")
	end)

	it("wants one use for each id and each part, with an id that fits the remote", function()
		local door = addDoor()
		local function add(id: string, at: Part)
			return function()
				service:Add({ Id = id, At = at, Text = "Open", OnUse = function() end })
			end
		end

		expect(add("door", newPart("Other", DOOR, workspace))).toThrow("already")
		expect(add("other", door)).toThrow("already")
		expect(add(string.rep("a", 33), newPart("Long", DOOR, workspace))).toThrow("32")
	end)
end)

describe("UseServerService states", function()
	it("goes by the strongest state that a system has said", function()
		local player = newPlayer(3)
		expect(service:GetState(player)).toBe("Walking")

		service:SetHands(player, 1)
		expect(service:GetState(player)).toBe("Carrying")
		service:SetState(player, "Bolts", "Bolting")
		expect(service:GetState(player)).toBe("Bolting")
		service:SetState(player, "Bolts", nil)
		expect(service:GetState(player)).toBe("Carrying")
	end)

	it("sees by itself who sits and who is down", function()
		local player = newPlayer(3)

		humanoidOf(player).Sit = true
		expect(service:GetState(player)).toBe("Sitting")
		humanoidOf(player).Health = 0
		expect(service:GetState(player)).toBe("Down")
		local nobody: StateRules.State = service:GetState({} :: any)
		expect(nobody).toBe("Down")
	end)
end)

describe("UseServerService slow-downs", function()
	local function expectSpeed(player: Player, factor: number, noRun: boolean, noJump: boolean)
		expect(player:GetAttribute("SpeedFactor")).toBeCloseTo(factor)
		expect(player:GetAttribute("NoRun")).toBe(noRun)
		expect(player:GetAttribute("NoJump")).toBe(noJump)
	end

	it("makes a player with a big part slower, until their hands are empty", function()
		local player = newPlayer(3)

		service:SetHands(player, 11)
		expectSpeed(player, 0.8, true, true)
		service:SetHands(player, nil)
		expectSpeed(player, 1, false, false)
	end)

	it("lets a player with something small run", function()
		local player = newPlayer(3)

		service:SlowDown(player, "Hunger", { Factor = 0.85 })
		service:SetHands(player, 2)

		expectSpeed(player, 0.85, false, false)
		expect(service:GetState(player)).toBe("Carrying")
	end)

	it("joins the reasons, and ends each one alone", function()
		local player = newPlayer(3)

		service:SlowDown(player, "Hunger", { Factor = 0.5 })
		service:SlowDown(player, "Thirst", { NoRun = true })
		expectSpeed(player, 0.5, true, false)
		service:SlowDown(player, "Hunger", nil)
		expectSpeed(player, 1, true, false)
	end)

	it("sees a slow-down that its system has changed", function()
		local player = newPlayer(3)
		local hunger = { Factor = 0.9 }

		service:SlowDown(player, "Hunger", hunger)
		hunger.Factor = 0.6
		service:SlowDown(player, "Hunger", hunger)

		expectSpeed(player, 0.6, false, false)
	end)

	it("refuses to stop a player or to make them faster", function()
		local player = newPlayer(3)

		for _, factor in { 0, -1, 1.5 } do
			expect(function()
				service:SlowDown(player, "Mistake", { Factor = factor })
			end).toThrow("Mistake")
		end
	end)

	it("forgets a player who left, also when a system still empties their hands", function()
		local player = newPlayer(3)
		service:SetHands(player, 11)

		service:RemovePlayer(player)
		service:SetHands(player, nil)

		expect(service:GetState(player)).toBe("Walking")
		-- Nothing was written for them any more.
		expectSpeed(player, 0.8, true, true)
	end)
end)
