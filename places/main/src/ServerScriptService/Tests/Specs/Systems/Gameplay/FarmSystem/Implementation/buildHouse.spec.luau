--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ArrivalRules = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalRules"
)
const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const FarmModels = require("@game/ServerScriptService/Tests/Fixtures/FarmModels")
const buildHouse = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildHouse"
)

const PLACE = CFrame.new(300, 12, 80) * CFrame.Angles(0, math.rad(-90), 0)
const FLOOR = 0.2
const BODY = 5
-- What _ArrivalSetup counts from a bed's middle to somebody who stands at its foot, and
-- between two who share a bed
const FOOT_OF_BED = CFrame.new(0, 0, -5.2)
const BESIDE = 2.5
-- Studs that _WakeUpSetup counts from the stove towards the middle of the floor
const FROM_STOVE = 6
-- The players of two farms with a crew of four each. The friends share their beds only
-- when all of them come to one farm.
const PLAYERS = 8

describe("The house", function()
	local parent: Folder
	local models: Folder?

	beforeEach(function()
		parent = Instance.new("Folder")
		parent.Parent = workspace
	end)

	afterEach(function()
		parent:Destroy()
		if models then
			models:Destroy()
			models = nil
		end
	end)

	local function build(finished: { string }?)
		if finished then
			local made = FarmModels.build(finished)
			made.Parent = ReplicatedStorage
			models = made
		end
		buildHouse.build(parent, PLACE)
	end

	local function overlapParams(): OverlapParams
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { parent }
		params.RespectCanCollide = true
		return params
	end

	local function rayParams(): RaycastParams
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { parent }
		params.RespectCanCollide = true
		return params
	end

	-- The names of all that is in the way of somebody who stands on this place of the
	-- floor and wants so many studs around them
	local function namesAt(place: CFrame, around: number): { string }
		local size = Vector3.new(2 * around, BODY, 2 * around)
		local middle = PLACE * place * CFrame.new(0, FLOOR + 0.05 + BODY / 2, 0)
		local names: { string } = {}
		for _, part in workspace:GetPartBoundsInBox(middle, size, overlapParams()) do
			table.insert(names, part.Name)
		end
		return names
	end

	-- What a look from one place of the house to another meets first
	local function between(from: Vector3, to: Vector3): string?
		local start = PLACE * from
		local hit = workspace:Raycast(start, PLACE * to - start, rayParams())
		return if hit then hit.Instance.Name else nil
	end

	local function named(name: string): { Instance }
		local list: { Instance } = {}
		for _, thing in parent:GetDescendants() do
			if thing.Name == name then
				table.insert(list, thing)
			end
		end
		return list
	end

	local function spotOf(player: number): (CFrame, number, number)
		local bed, before = ArrivalRules.bedOf(player, #FarmLayout.Beds)
		local spot = FarmLayout.Beds[bed] * FOOT_OF_BED * CFrame.new(0, 0, -BESIDE * before)
		return spot, bed, before
	end

	it("gives everybody who wakes up in a bed room to stand", function()
		build()
		for player = 1, PLAYERS do
			local spot, bed, before = spotOf(player)
			local around = if before == 0 or bed == 1 then 1.5 else 1.2
			expect(namesAt(spot, around)).toEqual({})
		end
	end)

	it("leaves the place beside the stove free, where somebody wakes up who fainted", function()
		build()
		local stove = FarmLayout.Stove.Position
		local spot = stove - stove.Unit * FROM_STOVE
		expect(namesAt(CFrame.new(spot), 2)).toEqual({})
		expect(between(spot + 4 * Vector3.yAxis, stove + 2 * Vector3.yAxis)).toBe("Block")
	end)

	it("leaves the front door its way into the house", function()
		build()
		local foot, size = buildHouse.Leaf.Foot, buildHouse.Leaf.Size
		-- The leaf without its edges, which touch its own frame, and without the first bit
		-- beside the hinge, which turns inside that frame
		local hinge, edge = 0.7, 0.1
		local leaf = Vector3.new(size.X - hinge - edge, size.Y - 2 * edge, size.Z)
		for degrees = 0, 90, 10 do
			local middle = PLACE
				* CFrame.new(foot)
				* CFrame.Angles(0, -math.rad(degrees), 0)
				* CFrame.new(hinge + leaf.X / 2, size.Y / 2, 0)
			expect(workspace:GetPartBoundsInBox(middle, leaf, overlapParams())).toEqual({})
		end
	end)

	it("has a doorway into both bedrooms, and walls beside them", function()
		build()
		local body = Vector3.new(2, BODY, 1.5)
		for _, bed in { 1, 3 } do
			local at = FarmLayout.Beds[bed].Position
			local from = CFrame.new(2, FLOOR + 0.1 + BODY / 2, at.Z)
			local way = PLACE:VectorToWorldSpace(Vector3.new(8, 0, 0))
			expect(workspace:Blockcast(PLACE * from, body, way, rayParams())).toBeNil()
		end
		-- Beside the doorways higher than furniture is, and over a doorway up to the ceiling
		for _, at in
			{ Vector2.new(-12, 7), Vector2.new(0, 7), Vector2.new(12, 7), Vector2.new(-6.4, 9.9) }
		do
			local from = Vector3.new(2, at.Y, at.X)
			expect(between(from, from + 10 * Vector3.xAxis)).toBe("InnerWall")
		end
	end)

	it("gives the owner a room of their own, and the friends one together", function()
		build()
		local eyes: { Vector3 } = {}
		for index, bed in FarmLayout.Beds do
			eyes[index] = bed.Position + 5 * Vector3.yAxis
		end
		for friend = 2, #eyes do
			expect(between(eyes[1], eyes[friend])).toBe("InnerWall")
		end
		expect(between(eyes[2], eyes[3])).toBeNil()
		expect(between(eyes[2], eyes[4])).toBeNil()
	end)

	it("lights every room, and only the big lamp throws shadows", function()
		build()
		local lamps, withShadows = named("Lamp"), 0
		expect(#lamps).toBe(3)
		for _, lamp in lamps do
			local light = lamp:FindFirstChildOfClass("PointLight") :: PointLight
			if light.Shadows then
				withShadows += 1
			end
		end
		expect(withShadows).toBe(1)
		for _, place in { FarmLayout.Beds[1], FarmLayout.Beds[2], FarmLayout.Stove } do
			local lit = 0
			for _, lamp in FarmLayout.HouseLamps do
				if
					between(lamp.At + 7 * Vector3.yAxis, place.Position + 5 * Vector3.yAxis) == nil
				then
					lit += 1
				end
			end
			expect(lit).toBeGreaterThan(0)
		end
	end)

	it("keeps the light of the small rooms off the snow", function()
		build()
		local half = FarmLayout.HouseSize / 2
		for _, lamp in named("Lamp") do
			local light = lamp:FindFirstChildOfClass("PointLight") :: PointLight
			if not light.Shadows then
				local at = PLACE:PointToObjectSpace((lamp :: BasePart).Position)
				local toWall = math.min(half.X - math.abs(at.X), half.Y - math.abs(at.Z))
				local toSnow = Vector2.new(toWall, at.Y).Magnitude
				-- The last stud of its range is as good as dark.
				expect(light.Range - toSnow).toBeLessThan(1)
			end
		end
	end)

	it("lets the light of the finished lamps up to the ceiling", function()
		build({ "house_lamp" })
		local shades = named("ShadeHouse")
		expect(#shades).toBe(3)
		for _, shade in shades do
			expect((shade :: BasePart).CastShadow).toBe(false)
		end
	end)

	it("has the finished house's wallpaper on both sides of its inner walls", function()
		build({ "house" })
		local walls = named("InnerWall")
		expect(#walls).toBeGreaterThan(8)
		for _, wall in walls do
			-- One strip of the picture is 5 studs high. A higher piece would show the next.
			expect((wall :: BasePart).Size.Y).toBeLessThanOrEqual(5)
			local faces: { [Enum.NormalId]: boolean } = {}
			for _, texture in wall:GetChildren() do
				if texture:IsA("Texture") then
					faces[texture.Face] = true
				end
			end
			expect(faces[Enum.NormalId.Front]).toBe(true)
			expect(faces[Enum.NormalId.Back]).toBe(true)
		end
	end)

	it("has plain inner walls while the finished house isn't there", function()
		build()
		expect(#named("InnerWall")).toBeGreaterThan(8)
		expect(#named("Wallpaper")).toBe(0)
	end)
end)
