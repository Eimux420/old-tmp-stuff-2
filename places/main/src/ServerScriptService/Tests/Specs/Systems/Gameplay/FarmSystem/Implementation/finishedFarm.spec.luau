--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const buildBarn = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildBarn"
)
const buildHouse = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildHouse"
)

const PLACE = CFrame.new(-300, 12, 80) * CFrame.Angles(0, math.rad(-90), 0)
-- What a finished model has its own of, so the block goes away
const GONE = { Chimney = true }

type Build = (parent: Instance, place: CFrame) -> Model

describe("the finished farm", function()
	local made: { Instance } = {}

	afterEach(function()
		for _, thing in made do
			thing:Destroy()
		end
		made = {}
	end)

	local function buildWith(build: Build): Folder
		local parent = Instance.new("Folder")
		parent.Parent = workspace
		table.insert(made, parent)
		build(parent, PLACE)
		return parent
	end

	-- All that somebody can bump into, as words that can be compared
	local function listHard(parent: Folder): { string }
		local list: { string } = {}
		for _, part in parent:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide and not GONE[part.Name] then
				local at = PLACE:PointToObjectSpace(part.Position)
				local size = part.Size
				table.insert(
					list,
					string.format(
						"%s %.2f %.2f %.2f, %.2f %.2f %.2f",
						part.Name,
						at.X,
						at.Y,
						at.Z,
						size.X,
						size.Y,
						size.Z
					)
				)
			end
		end
		table.sort(list)
		return list
	end

	const BUILDINGS: { { any } } = {
		{ "house", buildHouse.build },
		{ "barn", buildBarn.build },
	}
	it.each(BUILDINGS)(
		"is as hard as the grey one, block by block: %s",
		function(_: any, build: any)
			local grey = listHard(buildWith(build))
			local models = FarmModels.build()
			models.Parent = ReplicatedStorage
			table.insert(made, models)

			local finished = listHard(buildWith(build))

			expect(#grey).toBeGreaterThan(20)
			expect(finished).toEqual(grey)
		end
	)

	it("shows the finished house with its snow beside it, and no grey wall", function()
		local models = FarmModels.build({ "house", "house_snow" })
		models.Parent = ReplicatedStorage
		table.insert(made, models)

		local parent = buildWith(buildHouse.build)

		local house = parent:FindFirstChild("House") :: Model
		local shell = (house:FindFirstChild("house") :: Model):FindFirstChild("House") :: BasePart
		local wanted = PLACE * Vector3.new(0, 12.1, -0.9916)
		expect((shell.Position - wanted).Magnitude).toBeLessThan(0.001)
		expect((parent:FindFirstChild("SnowOnHouse") :: Model):FindFirstChild("house_snow")).never.toBeNil()
		for _, piece in house:GetChildren() do
			if piece.Name == "Wall" then
				expect(piece:FindFirstChild("Hidden")).never.toBeNil()
			end
		end
	end)
end)
