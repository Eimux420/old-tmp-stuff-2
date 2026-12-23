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
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")

const PLOT = MapCatalog.Plots[2]
const PLACE = FarmLayout.getFrame(PLOT)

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
		FreeFarm.put(PLOT, parent)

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
		FreeFarm.put(PLOT, parent)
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
		FreeFarm.put(PLOT, parent)
		expect(count("boards_house")).toBe(5)
		expect(count("boards_barn")).toBe(2)
		expect(count("sign_free_farm")).toBe(1)
	end)

	it("lets nobody in through the doors", function()
		FreeFarm.put(PLOT, parent)
		expect(hits(Vector3.new(-20, 3, 5), Vector3.new(-32, 3, 5))).toBe(true)
		expect(hits(Vector3.new(-5, 3, -30), Vector3.new(-5, 3, -45))).toBe(true)
		expect(hits(Vector3.new(5, 3, -30), Vector3.new(5, 3, -45))).toBe(true)
	end)

	it("stands once, and goes away whole", function()
		FreeFarm.put(PLOT, parent)
		FreeFarm.put(PLOT, parent)
		expect(#parent:GetChildren()).toBe(1)

		FreeFarm.takeAway(PLOT.Id)
		expect(#parent:GetChildren()).toBe(0)

		FreeFarm.put(PLOT, parent)
		expect(#parent:GetChildren()).toBe(1)
	end)
end)
