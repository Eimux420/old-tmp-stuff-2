--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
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
		{ "house", buildHouse.build, FarmLayout.HouseSize },
		{ "barn", buildBarn.build, FarmLayout.BarnSize },
	}
	it.each(BUILDINGS)(
		"is as hard as the grey one, block by block: %s",
		function(_: any, build: any)
			local grey = listHard(buildWith(build))
			local models = FarmModels.build()
			FarmModels.addFurniture(models)
			models.Parent = ReplicatedStorage
			table.insert(made, models)

			local finished = listHard(buildWith(build))

			expect(#grey).toBeGreaterThan(20)
			expect(finished).toEqual(grey)
		end
	)

	it("shines on the Kettu with the finished work lamp, and stands upright", function()
		local models = FarmModels.build({ "work_lamp" })
		models.Parent = ReplicatedStorage
		table.insert(made, models)

		local parent = buildWith(buildBarn.build)

		local lamp = parent:FindFirstChild("WorkLamp", true) :: Model
		local plain = lamp.PrimaryPart :: BasePart
		local finished = lamp:FindFirstChild("work_lamp") :: Model
		local stand = finished:FindFirstChild("Stand") :: BasePart
		local glow = finished:FindFirstChild("GlowHead") :: BasePart
		expect(stand.CFrame.UpVector.Y).toBeCloseTo(1, 4)
		-- The glow is 0.254 studs before the middle of the plain head.
		local wanted = plain.CFrame * Vector3.new(0, 0, -0.254)
		expect((glow.Position - wanted).Magnitude).toBeLessThan(0.01)
	end)

	it("gives every bed a blanket of its own colour", function()
		local models = FarmModels.build({ "bed" })
		models.Parent = ReplicatedStorage
		table.insert(made, models)

		local parent = buildWith(buildHouse.build)

		local colours: { [string]: boolean } = {}
		local count = 0
		for _, part in parent:GetDescendants() do
			if part.Name == "Blanket" and part:FindFirstAncestor("bed") then
				colours[(part :: BasePart).Color:ToHex()] = true
			end
		end
		for _ in colours do
			count += 1
		end
		expect(count).toBe(4)
	end)

	local function shellsOf(parent: Instance): { BasePart }
		local shells: { BasePart } = {}
		for _, thing in parent:GetDescendants() do
			if thing:IsA("BasePart") and thing.Name == "LightShell" then
				table.insert(shells, thing)
			end
		end
		return shells
	end

	it.each(BUILDINGS)(
		"keeps the light of the sky out of its room, where nobody sees how: %s",
		function(name: any, build: any, size: any)
			-- Its own walls are drawn, and do it by themselves.
			expect(#shellsOf(buildWith(build))).toBe(0)
			local models = FarmModels.build({ name, `{name}_snow` })
			models.Parent = ReplicatedStorage
			table.insert(made, models)

			local parent = buildWith(build)
			local shells = shellsOf(parent)

			local walls = 0
			for _, wall in parent:GetDescendants() do
				if wall:IsA("BasePart") and wall.Name == "Wall" then
					walls += 1
					local inside = 0
					for _, shell in shells do
						local away = wall.CFrame:PointToObjectSpace(shell.Position):Abs()
						local slack = (wall.Size - shell.Size) / 2 - away
						if math.min(slack.X, slack.Y, slack.Z) > 0.05 then
							inside += 1
						end
					end
					expect(inside).toBe(1)
				end
			end
			expect(#shells).toBe(walls + 1)
			for _, shell in shells do
				expect(shell.Transparency).toBe(0)
				expect(shell.CastShadow).toBe(true)
				expect(shell:FindFirstChild("Hidden")).toBeNil()
				expect(shell.CanCollide or shell.CanQuery or shell.CanTouch).toBe(false)
			end
			-- The one over the ceiling reaches nearly to every wall.
			for _, x in { -0.9, 0, 0.9 } do
				for _, z in { -0.9, 0, 0.9 } do
					local spot = PLACE * Vector3.new(x * size.X / 2, 0, z * size.Y / 2)
					local over = 0
					for _, shell in shells do
						local away = shell.CFrame:PointToObjectSpace(spot):Abs()
						if away.X < shell.Size.X / 2 and away.Z < shell.Size.Z / 2 then
							over += 1
						end
					end
					expect(over).toBe(1)
				end
			end
		end
	)

	it.each(BUILDINGS)("has a room light at night: %s", function(_: any, build: any, size: any)
		buildWith(build)
		local eyes = PLACE * Vector3.new(0.3 * size.X, 5, 0.3 * size.Y)
		expect(SeasonSharedService:GetRoomLight(eyes)).toEqual(SeasonSharedService.LampLight)
		local yard = PLACE * Vector3.new(0, 5, -size.Y / 2 - 1)
		expect(SeasonSharedService:GetRoomLight(yard)).toBeNil()
	end)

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
