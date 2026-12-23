--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const FreeFarm = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/FreeFarm"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

const PLOT = MapCatalog.Plots[2]
const PLACE = FarmLayout.getFrame(PLOT)

local function doNothing() end

describe("FreeFarm", function()
	local parent: Folder
	local models: Folder?

	beforeEach(function()
		parent = Instance.new("Folder")
		parent.Parent = workspace
	end)

	afterEach(function()
		FreeFarm.takeAway(PLOT.Id)
		parent:Destroy()
		if models then
			models:Destroy()
			models = nil
		end
	end)

	local function useFinished()
		local made = FarmModels.build()
		made.Parent = ReplicatedStorage
		models = made
	end

	local function count(name: string): number
		local found = 0
		for _, thing in parent:GetDescendants() do
			if thing.Name == name then
				found += 1
			end
		end
		return found
	end

	-- What somebody bumps into who walks from one place of the farm to another
	local function hits(from: Vector3, to: Vector3): boolean
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { parent }
		params.RespectCanCollide = true
		local start = PLACE * from
		return workspace:Raycast(start, PLACE * to - start, params) ~= nil
	end

	const LOOKS: { { any } } = { { "grey", false }, { "finished", true } }
	it.each(LOOKS)("is dark inside: %s", function(_: any, isFinished: any)
		if isFinished then
			useFinished()
		end
		FreeFarm.put(PLOT, parent, doNothing)

		local parts = 0
		for _, thing in parent:GetDescendants() do
			expect(thing:IsA("Light")).toBe(false)
			if thing:IsA("BasePart") then
				parts += 1
				expect(thing.Material).never.toBe(Enum.Material.Neon)
			end
		end
		expect(parts).toBeGreaterThan(50)
	end)

	it("has boards over all seven windows, and the sign", function()
		FreeFarm.put(PLOT, parent, doNothing)
		expect(count("Pane")).toBe(7)
		expect(count("Boards")).toBe(7)

		-- Every window has its boards right before it.
		local boards: { BasePart } = {}
		for _, thing in parent:GetDescendants() do
			if thing.Name == "Boards" then
				table.insert(boards, thing :: BasePart)
			end
		end
		for _, thing in parent:GetDescendants() do
			if thing.Name == "Pane" then
				local nearest = math.huge
				for _, board in boards do
					local away = (board.Position - (thing :: BasePart).Position).Magnitude
					nearest = math.min(nearest, away)
				end
				expect(nearest).toBeLessThan(0.8)
			end
		end
		expect(count("FreeFarmSign")).toBe(1)
	end)

	it("shows the finished boards and the finished sign", function()
		useFinished()
		FreeFarm.put(PLOT, parent, doNothing)
		expect(count("boards_house")).toBe(5)
		expect(count("boards_barn")).toBe(2)
		expect(count("sign_free_farm")).toBe(1)
	end)

	it("lets nobody in through the doors", function()
		FreeFarm.put(PLOT, parent, doNothing)
		expect(hits(Vector3.new(-20, 3, 5), Vector3.new(-32, 3, 5))).toBe(true)
		expect(hits(Vector3.new(-5, 3, -30), Vector3.new(-5, 3, -45))).toBe(true)
		expect(hits(Vector3.new(5, 3, -30), Vector3.new(5, 3, -45))).toBe(true)
	end)

	-- A thing as the item system shows it, on the floor of the barn or somewhere else
	local function lay(place: Vector3, at: string): Model
		local thing = Instance.new("Model")
		local part = Instance.new("Part")
		part.Anchored = true
		part.Parent = thing
		thing.PrimaryPart = part
		thing:PivotTo(PLACE * CFrame.new(place))
		thing:SetAttribute("At", at)
		thing:AddTag(ItemSharedService.Tag)
		thing.Parent = parent
		return thing
	end

	local function placeOf(thing: Model): Vector3
		return PLACE:PointToObjectSpace(thing:GetPivot().Position)
	end

	it("shuts in nothing that belongs to somebody else", function()
		local inBarn =
			{ lay(Vector3.new(5, 1, -58), "world"), lay(Vector3.new(-9, 1, -50), "world") }
		local inHouse = lay(Vector3.new(-42, 1, 5), "world")
		local inYard = lay(Vector3.new(20, 1, 20), "world")
		local held = lay(Vector3.new(0, 3, -58), "hands")

		FreeFarm.put(PLOT, parent, doNothing)

		for _, thing in { inBarn[1], inBarn[2], inHouse } do
			expect(placeOf(thing).Z).toBeGreaterThan(100)
		end
		expect((placeOf(inBarn[1]) - placeOf(inBarn[2])).Magnitude).toBeGreaterThan(3)
		expect(placeOf(inYard).Z).toBeCloseTo(20, 2)
		expect(placeOf(held).Z).toBeCloseTo(-58, 2)
	end)

	it("brings out a van that stands in the barn or in its doorway, and no other", function()
		local vehicles: any = VehicleServerService
		local getCars, move = vehicles.GetCars, vehicles.Move
		local moved: { string } = {}
		local cars: { Model } = {}
		const PARKED: { [string]: number } = { ["a.1"] = -58, ["b.1"] = -32, ["c.1"] = 40 }
		for uid, z in PARKED do
			local car = lay(Vector3.new(0, 4, z), "none")
			car:SetAttribute("Uid", uid)
			local body = car.PrimaryPart :: BasePart
			body.Size = Vector3.new(7, 7, 18)
			table.insert(cars, car)
		end
		vehicles.GetCars = function()
			return cars
		end
		vehicles.Move = function(_, uid: string, place: CFrame)
			table.insert(moved, uid)
			expect(PLACE:PointToObjectSpace(place.Position).Z).toBeGreaterThan(40)
			return true
		end

		FreeFarm.put(PLOT, parent, doNothing)

		vehicles.GetCars, vehicles.Move = getCars, move
		table.sort(moved)
		expect(moved).toEqual({ "a.1", "b.1" })
	end)

	it("never shows up when somebody gets the plot while it is being built", function()
		FreeFarm.put(PLOT, parent, function()
			FreeFarm.takeAway(PLOT.Id)
		end)
		expect(#parent:GetChildren()).toBe(0)
	end)

	it("stands once, and goes away whole", function()
		FreeFarm.put(PLOT, parent, doNothing)
		FreeFarm.put(PLOT, parent, doNothing)
		expect(#parent:GetChildren()).toBe(1)

		FreeFarm.takeAway(PLOT.Id)
		expect(#parent:GetChildren()).toBe(0)

		FreeFarm.put(PLOT, parent, doNothing)
		expect(#parent:GetChildren()).toBe(1)
	end)
end)
