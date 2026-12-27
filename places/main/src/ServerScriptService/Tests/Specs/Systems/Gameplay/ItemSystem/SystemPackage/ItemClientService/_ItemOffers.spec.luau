--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ItemOffers = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemClientService/_ItemOffers"
)
const ItemWorld =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemWorld")

const HERE = Vector3.new(4000, 700, 4000)
-- Where a player stands at the back door, further back, and beside the van.
const AT_DOOR = HERE + Vector3.new(0, 0, 9)
const FURTHER = HERE + Vector3.new(0, 0, 12)
const BESIDE = HERE + Vector3.new(5, 0, 5)

local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newRoot(position: Vector3): Part
	local root = Instance.new("Part")
	root.Anchored = true
	root.Position = position
	root.Parent = workspace
	table.insert(made, root)
	return root
end

local function newVan(): ItemWorld.Vehicle
	local root = newRoot(HERE)
	local points: { Attachment } = {}
	for _, place in { { -1.1, 3.7 }, { 1.1, 3.7 }, { -1.1, 6.4 }, { 1.1, 6.4 } } do
		local point = Instance.new("Attachment")
		point.Position = Vector3.new(place[1], 0, place[2])
		point.Parent = root
		table.insert(points, point)
	end
	return { Uid = "a.van", Root = root, Points = points }
end

local function newThing(uid: string, at: string, position: Vector3): ItemWorld.Thing
	local model = Instance.new("Model")
	table.insert(made, model)
	return {
		Uid = uid,
		Type = "wheel_steel",
		Model = model,
		Root = newRoot(position),
		At = at,
		IsBroken = false,
	}
end

-- What the buttons say, with the place that each would use.
local function read(offers: { ItemOffers.Offer }): { string }
	local list: { string } = {}
	for _, offer in offers do
		table.insert(list, `{offer.Text} {offer.At}`)
	end
	return list
end

describe("with full hands", function()
	it("offers the first free place from anywhere at the door", function()
		local van, held = newVan(), newThing("w1", "hands:1", AT_DOOR)
		local others = {
			held,
			newThing("w2", "cargo:a.van:3", HERE),
			newThing("w3", "cargo:a.van:4", HERE),
		}

		for _, from in { AT_DOOR, FURTHER } do
			expect(read(ItemOffers.carrying(held, others, { van }, from))).toEqual({
				"Load wheel cargo:a.van:1",
			})
		end
	end)

	it("says so when all four places are full", function()
		local van, held = newVan(), newThing("w1", "hands:1", AT_DOOR)
		local things = { held }
		for number = 1, 4 do
			table.insert(things, newThing(`c{number}`, `cargo:a.van:{number}`, HERE))
		end

		expect(read(ItemOffers.carrying(held, things, { van }, AT_DOOR))).toEqual({
			"No room left in here ",
		})
	end)

	it("offers nothing beside the van", function()
		local van, held = newVan(), newThing("w1", "hands:1", BESIDE)

		expect(ItemOffers.carrying(held, { held }, { van }, BESIDE)).toEqual({})
	end)
end)

describe("with empty hands", function()
	it("offers what lies around, and what is in the van only from behind", function()
		local van = newVan()
		local things = {
			newThing("w1", "world", AT_DOOR),
			newThing("w2", "cargo:a.van:3", HERE + Vector3.new(-1.1, 0, 6.4)),
			newThing("w3", "hands:7", AT_DOOR),
			newThing("w4", "car:v1:wheel_fl", AT_DOOR),
		}

		expect(read(ItemOffers.onFoot(things, { van }, AT_DOOR))).toEqual({
			"Pick up wheel ",
			"Take out wheel cargo:a.van:3",
		})
		expect(read(ItemOffers.onFoot(things, { van }, BESIDE))).toEqual({ "Pick up wheel " })
	end)

	it("offers what lies deep in the van from anywhere at the door", function()
		local thing = newThing("w1", "cargo:a.van:1", HERE + Vector3.new(-1.1, 0, 3.7))

		expect(read(ItemOffers.onFoot({ thing }, { newVan() }, FURTHER))).toEqual({
			"Take out wheel cargo:a.van:1",
		})
	end)
end)

describe("a thing with a note", function()
	it("shows it on every button about it", function()
		local van = newVan()
		local lying = newThing("w1", "world", AT_DOOR)
		local loaded = newThing("w2", "cargo:a.van:3", HERE + Vector3.new(-1.1, 0, 6.4))
		local held = newThing("w3", "hands:1", AT_DOOR)
		lying.Note, loaded.Note, held.Note = "10 L", "empty", "6.5 L"

		local onFoot = ItemOffers.onFoot({ lying, loaded }, { van }, AT_DOOR)
		local carrying = ItemOffers.carrying(held, { held }, { van }, AT_DOOR)

		expect(onFoot[1].Note).toBe("10 L")
		expect(onFoot[2].Note).toBe("empty")
		expect(carrying[1].Note).toBe("6.5 L")
	end)
end)

describe("a broken thing", function()
	it("is called broken", function()
		local thing = newThing("w1", "world", HERE)
		thing.IsBroken = true

		local offers = ItemOffers.onFoot({ thing }, {}, HERE)

		expect(offers[1].Text).toBe("Pick up broken wheel")
	end)
end)

describe("a box", function()
	const PISTONS = { Uid = "a.1", Type = "pistons_1300", State = "good" }

	local function newBox(inside: { any }): ItemWorld.Box
		return { Id = "a.motor", Title = "MOTOR", Root = newRoot(HERE), Inside = inside }
	end

	it("can be opened by somebody who stands at it", function()
		local box = newBox({ PISTONS })

		expect(ItemOffers.atBoxes({ box }, HERE + Vector3.xAxis * 5)[1].Kind).toBe("Open")
		expect(ItemOffers.atBoxes({ box }, HERE + Vector3.xAxis * 9)).toEqual({})
	end)

	it("says so when nothing is left in it", function()
		local offer = ItemOffers.atBoxes({ newBox({}) }, HERE)[1]

		expect(offer.Kind).toBe("Empty")
		expect(offer.Look).toBe("Refused")
	end)
end)
