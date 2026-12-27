--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PumpButton = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/PumpButton"
)

const PRICE = 2.5
-- Up in the air, away from everything the open place holds
const PUMP = Vector3.new(3000, 800, -3000)
const WIDTH = 7
-- These vans belong to no farm, so it makes no difference who asks.
const NOBODY = (nil :: any) :: Player

-- What a test made, to destroy after it
local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

-- A van whose nearest side is this many studs from the pump
local function addVan(away: number, fuel: number): Model
	local van = Instance.new("Model")
	local body = Instance.new("Part")
	body.Anchored = true
	body.Size = Vector3.new(WIDTH, 8, 18)
	body.Position = PUMP + Vector3.new(away + WIDTH / 2, 0, 0)
	body.Parent = van
	van:SetAttribute("Fuel", fuel)
	van:AddTag("Engine")
	van.Parent = workspace
	table.insert(made, van)
	return van
end

describe("PumpButton.findVan", function()
	it("finds the nearest van that the hose reaches", function()
		addVan(12, 25)
		local near = addVan(3, 25)

		expect(PumpButton.findVan(NOBODY, PUMP)).toBe(near)
	end)

	it("finds a van in the middle of the lane, and none farther away", function()
		local van = addVan(11, 25)
		expect(PumpButton.findVan(NOBODY, PUMP)).toBe(van)

		van:PivotTo(van:GetPivot() + Vector3.new(4, 0, 0))
		expect(PumpButton.findVan(NOBODY, PUMP)).toBeNil()
	end)
end)

describe("PumpButton.note", function()
	it("says what a full tank costs before the press", function()
		expect(PumpButton.note(addVan(3, 25), PRICE)).toBe("25 L for 63 D")
	end)

	it("asks for the van when none is near", function()
		expect(PumpButton.note(nil, PRICE)).toBe("bring the van closer")
	end)

	it("has nothing to say beside a full tank", function()
		expect(PumpButton.note(addVan(3, 49.8), PRICE)).toBeNil()
	end)
end)
