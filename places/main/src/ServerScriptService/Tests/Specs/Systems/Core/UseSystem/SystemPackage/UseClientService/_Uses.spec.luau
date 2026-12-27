--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Uses = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_Uses"
)

-- Up in the air, away from everything the open place holds.
const PLACE = Vector3.new(3000, 800, 3000)

-- What a test made, to destroy after it.
local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

-- Something a player can use, as the server's attributes describe it.
local function addThing(attributes: { [string]: string | number | boolean }): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.Size = Vector3.new(4, 1, 1)
	part.Position = PLACE
	for name, value in attributes do
		part:SetAttribute(name, value)
	end
	part:AddTag("Use")
	part.Parent = workspace
	table.insert(made, part)
	return part
end

-- A player this many studs from the end of the thing.
local function away(distance: number): Vector3
	return PLACE + Vector3.new(2 + distance, 0, 0)
end

describe("Uses.ofServer", function()
	it("lists a thing with all that the server says about it", function()
		local jack = addThing({
			UseId = "jack",
			UseText = "Lower the car",
			UseNote = "Nordia Kettu",
			UseWithFullHands = true,
			UseHold = 3,
			UseWeight = -0.5,
		})

		local uses = Uses.ofServer(away(6.9))

		expect(#uses).toBe(1)
		expect(uses[1].Key).toBe("use:jack")
		expect(uses[1].Place).toBe(jack)
		expect(uses[1].Text).toBe("Lower the car")
		expect(uses[1].Note).toBe("Nordia Kettu")
		expect(uses[1].WithFullHands).toBe(true)
		expect(uses[1].Hold).toBe(3)
		expect(uses[1].Weight).toBe(-0.5)
	end)

	it("needs only a tap and empty hands unless the server says more", function()
		addThing({ UseId = "bell", UseText = "Ring" })

		local bell = Uses.ofServer(away(1))[1]

		expect(bell.Hold).toBeNil()
		expect(bell.Note).toBeNil()
		expect(bell.Weight).toBeNil()
		expect(bell.WithFullHands).toBe(false)
	end)

	it("counts the reach from the nearest side, and as far as the server says", function()
		local board = addThing({ UseId = "board", UseText = "Read" })
		expect(#Uses.ofServer(away(6.9))).toBe(1)
		expect(#Uses.ofServer(away(7.1))).toBe(0)

		board:SetAttribute("UseReach", 16)
		expect(#Uses.ofServer(away(15.9))).toBe(1)
	end)

	it("leaves out a thing whose words have not come yet", function()
		addThing({ UseId = "half" })
		expect(#Uses.ofServer(away(1))).toBe(0)
	end)
end)

describe("Uses.blockWhen", function()
	it("says why not on grey tape, for as long as there is a reason", function()
		addThing({
			UseId = "empty-board",
			UseText = "Take 6 letters",
			UseNote = "80 D",
			UseHold = 1,
			UseWeight = 2,
		})
		local whyNot: string? = "New jobs come at 07:00"
		Uses.blockWhen("empty-board", function()
			return whyNot
		end)

		local uses = Uses.ofServer(away(1))

		expect(#uses).toBe(1)
		expect(uses[1].Key).toBe("use:empty-board")
		expect(uses[1].Text).toBe("New jobs come at 07:00")
		expect(uses[1].Look).toBe("Blocked")
		expect(uses[1].Weight).toBe(2)
		expect(uses[1].Note).toBeNil()
		expect(uses[1].Hold).toBeNil()
		-- To put a thing down wouldn't help.
		expect(uses[1].WithFullHands).toBe(true)

		whyNot = nil
		local board = Uses.ofServer(away(1))[1]
		expect(board.Text).toBe("Take 6 letters")
		expect(board.Look).toBeNil()
		expect(board.Hold).toBe(1)
	end)

	it("says nothing out of reach", function()
		addThing({ UseId = "far-board", UseText = "Take 6 letters" })
		Uses.blockWhen("far-board", function()
			return "New jobs come at 07:00"
		end)
		expect(#Uses.ofServer(away(7.1))).toBe(0)
	end)
end)

describe("Uses.carOf", function()
	it("knows the car of a seat, and that a door is no seat", function()
		local van = Instance.new("Model")
		local seat, door = Instance.new("Seat"), Instance.new("Part")
		seat.Parent = van
		door.Parent = van
		table.insert(made, van)

		expect(Uses.carOf(seat)).toBe(van)
		expect(Uses.carOf(door)).toBeNil()
	end)

	it("has no car for a chair that stands on its own", function()
		local chair = Instance.new("Seat")
		chair.Parent = workspace
		table.insert(made, chair)

		expect(Uses.carOf(chair)).toBeNil()
	end)
end)
