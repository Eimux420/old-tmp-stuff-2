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

describe("Uses.change", function()
	-- What the buttons of a player beside these things say
	local function read(): { string }
		local texts: { string } = {}
		for _, use in Uses.ofServer(away(1)) do
			table.insert(texts, use.Text)
		end
		table.sort(texts)
		return texts
	end

	it("shows a use of that kind as the system says, or not at all", function()
		addThing({ UseId = "well:1", UseText = "Drink" })
		addThing({ UseId = "wellington", UseText = "Put on" })
		local isDry = false
		Uses.change("well", function(use: Uses.Use): Uses.Use?
			use.Text = `{use.Text} from the well`
			return if isDry then nil else use
		end)

		expect(read()).toEqual({ "Drink from the well", "Put on" })
		isDry = true
		expect(read()).toEqual({ "Put on" })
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
