--!strict

const ServerStorage = game:GetService("ServerStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterAll = JestGlobals.afterAll
const beforeAll = JestGlobals.beforeAll
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const SeasonGround = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonGround"
)
const SeasonMap = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/_SeasonTest/_SeasonMap"
)
const SeasonServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonServerService"
)
const SeasonTestMap = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/SeasonTestMap"
)

const Paths = SeasonTestMap.Paths
-- Terrain can be hit by a ray a moment after it was written.
const SETTLE = 1
const SLOW = 60000
-- In studs: the terrain is made of cells of 4 studs
const HEIGHT_SLACK = 0.5

local function cast(place: Vector2, ignoresWater: boolean): RaycastResult?
	local params = RaycastParams.new()
	params.IgnoreWater = ignoresWater
	return workspace:Raycast(SeasonTestMap.toWorld(place, 60), Vector3.new(0, -120, 0), params)
end

-- What a wheel feels halfway along a path.
local function getSurfaceOf(name: string): string?
	local steps = SeasonTestMap.walk(Paths[name], 4)
	local hit = cast(steps[math.ceil(#steps / 2)].Place, true)
	return if hit then SeasonGround.getSurface(hit) else nil
end

-- The variant that a terrain slot is drawn with.
local function getVariant(slot: number): string
	local _, variant: string? = workspace.Terrain:GetMaterialSlot(slot)
	return variant or ""
end

local function newRobot(place: Vector2, height: number): Model
	local body = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Anchored = true
	root.CFrame = CFrame.new(SeasonTestMap.toWorld(place, height))
	root.Parent = body
	local head = root:Clone()
	head.Name = "Head"
	head.Parent = body
	body.PrimaryPart = root
	Instance.new("Humanoid").Parent = body
	body:AddTag(SeasonServerService.RobotTag)
	body.Parent = workspace
	return body
end

local function waitForTurn()
	while SeasonServerService:IsTurning() do
		task.wait()
	end
	task.wait(SETTLE)
end

describe("the season test's map", function()
	beforeAll(function()
		local numbers = SeasonMap.buildAsync()
		print("[season map]", game:GetService("HttpService"):JSONEncode(numbers))
		task.wait(SETTLE)
	end, SLOW)

	afterAll(function()
		SeasonServerService:SetSeason("Winter")
		const WIDTH = 2 * (SeasonTestMap.Half + SeasonTestMap.Ridge)
		workspace.Terrain:FillBlock(
			CFrame.new(SeasonTestMap.toWorld(Vector2.zero, 0)),
			Vector3.new(WIDTH, 200, WIDTH),
			Enum.Material.Air
		)
		for _, folder in
			{ workspace:FindFirstChild("SeasonMap"), ServerStorage:FindFirstChild("OtherSeason") }
		do
			(folder :: Instance):ClearAllChildren()
		end
	end, SLOW)

	it("stands as high as the plan says", function()
		for name, path in Paths do
			for _, step in SeasonTestMap.walk(path, 60) do
				local hit = cast(step.Place, true)
				local wanted = SeasonTestMap.getHeight(step.Place)

				expect(hit and hit.Instance.Name).toBeDefined()
				if hit and hit.Instance == workspace.Terrain then
					expect(math.abs(hit.Position.Y - wanted)).toBeLessThan(HEIGHT_SLACK)
				elseif hit then
					-- Only the ramp's slab lies over a path.
					expect({ name, hit.Instance.Name }).toEqual({ "RampDrive", "Ramp" })
				end
			end
		end
	end)

	it("is winter first, with ice on the lake", function()
		local hit = cast(Vector2.new(-600, 200), false)

		expect(hit and hit.Instance.Name).toBe("Ice")
		expect(hit and hit.Position.Y).toBeCloseTo(SeasonTestMap.Ice)
		expect(getSurfaceOf("LoopRoad")).toBe("PackedSnow")
		expect(getSurfaceOf("GravelTrack")).toBe("FreshSnow")
		expect(getSurfaceOf("VillageStreet")).toBe("DryAsphalt")
	end)

	it("turns to summer and brings everybody on the ice ashore", function()
		local robot = newRobot(Vector2.new(-1150, 300), 4)

		expect(SeasonServerService:TurnYear(0)).toBe(true)
		expect(SeasonServerService:TurnYear(0)).toBe(false)
		waitForTurn()

		expect(SeasonServerService:GetSeason()).toBe("Summer")
		expect(SeasonServerService:GetTurn()).toBe(1)
		expect(SeasonTestMap.isOnLake(robot:GetPivot().Position)).toBe(false)
		expect(robot:GetPivot().Position.Y).toBeGreaterThan(SeasonTestMap.Ice)
		local hit = cast(Vector2.new(-600, 200), false)
		expect(hit and hit.Material).toBe(Enum.Material.Water)
		for name, path in Paths do
			local ground = GroundCatalog.getById(path.Ground)
			if ground and name ~= "RampDrive" then
				const FELT = getSurfaceOf(name) or "nothing"
				expect({ name, FELT }).toEqual({ name, ground.Summer.Surface })
			end
		end
		print(
			"[season turn]",
			game:GetService("HttpService"):JSONEncode(SeasonServerService:GetTimings())
		)
		robot:Destroy()
	end, SLOW)

	it("lets winter's patterns load before the year turns to it", function()
		local field = GroundCatalog.getById("Field")
		assert(field, "There is a field")
		expect(getVariant(GroundCatalog.getNextSlot(field))).toBe("")

		SeasonServerService:TurnYear(0)

		expect(getVariant(GroundCatalog.getNextSlot(field))).toBe("SnowOnGrass")
		expect(getVariant(field.Slot)).toBe("")
		waitForTurn()
		expect(getVariant(field.Slot)).toBe("SnowOnGrass")

		SeasonServerService:TurnYear(0)
		waitForTurn()
	end, SLOW)

	it("feels mud on the lane where the server lets it lie", function()
		local lane = SeasonTestMap.walk(Paths.FarmLane, 4)
		local muddy = (SeasonTestMap.MuddyFrom + SeasonTestMap.MuddyTo) / 2
		local place = lane[math.round(muddy * #lane)].Place
		SeasonServerService:SetMud("MuddyLane", 2)
		task.wait(SETTLE)

		local hit = cast(place, true)
		expect(hit and SeasonGround.getSurface(hit)).toBe("Mud2")
		expect(getSurfaceOf("YardDrive")).toBe("Gravel")
	end, SLOW)

	it("turns back to winter, out of the water and without the mud", function()
		local robot = newRobot(Vector2.new(-300, -400), 0)

		SeasonServerService:TurnYear(0)
		waitForTurn()

		expect(SeasonServerService:GetSeason()).toBe("Winter")
		expect(SeasonServerService:GetMud("MuddyLane")).toBe(0)
		expect(SeasonTestMap.isOnLake(robot:GetPivot().Position)).toBe(false)
		local hit = cast(Vector2.new(-600, 200), false)
		expect(hit and hit.Instance.Name).toBe("Ice")
		expect(getSurfaceOf("LoopRoad")).toBe("PackedSnow")
		print(
			"[season turn]",
			game:GetService("HttpService"):JSONEncode(SeasonServerService:GetTimings())
		)
		robot:Destroy()
	end, SLOW)
end)
