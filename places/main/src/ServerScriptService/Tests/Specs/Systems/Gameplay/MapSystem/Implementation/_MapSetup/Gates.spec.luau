--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const Signs = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Signs"
)
const Yards = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Yards"
)

describe("the finished gates", function()
	local made: { Instance } = {}

	afterEach(function()
		for _, thing in made do
			thing:Destroy()
		end
		made = {}
	end)

	it("stand between the grey posts, each with the name of its farm", function()
		local models = FarmModels.build()
		models.Parent = ReplicatedStorage
		table.insert(made, models)
		local land = Instance.new("Folder")
		table.insert(made, land)

		Yards.build(land)
		Signs.build(land)

		for _, name in { "Koivuranta", "Granlund" } do
			local board = land:FindFirstChild(name, true) :: BasePart
			local nearest: BasePart? = nil
			for _, beam in land:GetDescendants() do
				if
					beam.Name == "GateBeam"
					and beam:IsA("BasePart")
					and (beam.Position - board.Position).Magnitude < 10
				then
					nearest = beam
				end
			end
			assert(nearest, `the board {name} hangs in no gate`)
			expect(nearest:FindFirstChild("Hidden")).never.toBeNil()
			local offset = nearest.CFrame:PointToObjectSpace(board.Position)
			expect(math.abs(offset.X)).toBeLessThan(0.01)
			expect(math.abs(offset.Z)).toBeLessThan(0.01)
			-- As wide as the beam runs, and not across the lane
			local along = nearest.CFrame.RightVector:Dot(board.CFrame.RightVector)
			expect(math.abs(along)).toBeCloseTo(1, 4)
		end
	end)
end)
