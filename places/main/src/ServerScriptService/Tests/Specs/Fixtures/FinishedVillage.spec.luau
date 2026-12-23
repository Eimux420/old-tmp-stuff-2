--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const Village = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Village"
)
const World = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels/World") :: any

const HOUSES = { "House1", "House2", "House3", "House4", "House5", "House6" }

-- One for all specs, because each of its doors can only be there once.
const map = Instance.new("Folder")
const takeAway = FinishedModels.put()
Village.build(map)
takeAway()
const village = map:FindFirstChild("Village") :: Instance

local function find(parent: Instance, name: string): any
	local found = parent:FindFirstChild(name, true)
	assert(found, `{parent.Name} has no {name}`)
	return found
end

-- Where a finished mesh is off from where the model maker has it, for a model with its
-- zero point at at
local function off(name: string, mesh: string, piece: BasePart, at: CFrame): number
	local middle = World.models[name].meshes[mesh].middle
	return (at * Vector3.new(middle[1], middle[2], middle[3]) - piece.Position).Magnitude
end

-- The place of a house on the ground, from its plain foundation
local function placeOf(house: Instance): CFrame
	return find(house, "Foundation").CFrame * CFrame.new(0, 1.2, 0)
end

describe("the finished village", function()
	it("puts each house, its colour and its snow over the plain one", function()
		for number, name in HOUSES do
			local house = find(village, name)
			local look, place = `house_{number}`, placeOf(house)
			local walls: BasePart = find(find(house, look), "House")
			expect(off(look, "House", walls, place)).toBeLessThan(0.01)
			expect(walls.Color).toEqual(find(house, "Gable").Color)
			local snow = find(village, `{look}_snow`)
			expect(off(`{look}_snow`, "Snow", find(snow, "Snow"), place)).toBeLessThan(0.01)
			expect(snow:HasTag(SeasonSharedService.Tags.Winter.Far)).toBe(true)
			expect(village:FindFirstChild(`SnowOn{name}`)).toBeNil()
		end
	end)

	it("hides the plain blocks, which stay solid for players and the camera", function()
		for _, house in { find(village, "House1"), find(village, "Church") } do
			for _, piece in house:GetChildren() do
				if piece:IsA("BasePart") then
					expect(piece.CanCollide).toBe(true)
					local hiders = 0
					for _, thing in piece:GetChildren() do
						hiders += if thing.Name == "OutOfSight" then 1 else 0
					end
					expect(if piece.Transparency == 1 then 1 else hiders).toBe(1)
				end
			end
		end
	end)

	it("lights the finished windows, and no plain one", function()
		for _, name in { "House1", "House3", "Church" } do
			local house = find(village, name)
			local tagged = {}
			for _, piece in house:GetDescendants() do
				if piece:HasTag(MapSharedService.WindowTag) then
					table.insert(tagged, piece.Name)
				end
			end
			expect(tagged).toEqual({ "GlowWindows" })
			local windows = find(house, "GlowWindows")
			local light = windows:FindFirstChildWhichIsA("SpotLight")
			-- To the front of the house, where the door is
			local front = windows.CFrame:VectorToWorldSpace(Vector3.FromNormalId(light.Face))
			local place = if name == "Church"
				then placeOf(house) * CFrame.Angles(0, -math.pi / 2, 0)
				else placeOf(house)
			expect(front:Dot(place.LookVector)).toBeCloseTo(1)
		end
	end)

	it("puts the church and its tower on the plain ones", function()
		local church = find(village, "Church")
		local place = placeOf(church) * CFrame.Angles(0, -math.pi / 2, 0)
		expect(off("church", "Tower", find(find(church, "church"), "Tower"), place)).toBeLessThan(
			0.01
		)
		local plain = church:FindFirstChild("Tower") :: BasePart
		local finished = find(find(church, "church"), "Tower") :: BasePart
		expect(((plain.Position - finished.Position) * Vector3.new(1, 0, 1)).Magnitude).toBeLessThan(
			2
		)
	end)

	it("hangs the finished door on the leaf that swings", function()
		for _, name in { "House3", "House4" } do
			local house = find(village, name)
			local leaf: BasePart = find(house, "DoorLeaf")
			local door: BasePart = find(find(house, "home_door"), "Door")
			expect((door.Position - leaf.Position).Magnitude).toBeLessThan(0.01)
			expect(door.Anchored).toBe(false)
			expect(find(door, "BodyWeld").Part0).toBe(leaf)
		end
	end)

	it("lights the glass of the finished street lamps", function()
		local lamps = find(village, "StreetLamps")
		local count = 0
		for _, lamp in lamps:GetChildren() do
			if lamp.Name == "Lamp" then
				count += 1
				local glass = find(lamp, "GlowLamp")
				expect(glass:HasTag(MapSharedService.StreetLampTag)).toBe(true)
				expect(glass:FindFirstChildWhichIsA("SpotLight")).never.toBeNil()
				expect(find(lamp, "Head"):HasTag(MapSharedService.StreetLampTag)).toBe(false)
			end
		end
		expect(count).toBe(12)
	end)

	it("keeps the mailboxes and gives each its own number", function()
		for number = 1, 6 do
			local mailbox = find(village, `Mailbox{number}`)
			expect(mailbox:GetAttribute("House")).toBe(number)
			expect(mailbox.PrimaryPart.Name).toBe("Box")
			local plate: BasePart = find(mailbox, `Number{number}`)
			local box: BasePart = find(mailbox, "Mailbox")
			expect((plate.Position - box.Position).Magnitude).toBeLessThan(2.5)
		end
		expect(find(village, "JobBoard").PrimaryPart.Name).toBe("Cork")
		expect(find(find(village, "JobBoard"), "Notes")).never.toBeNil()
	end)

	it("leaves the way to each door free of the garden fence", function()
		local fences, steps = 0, 0
		for _, model in village:GetChildren() do
			if model.Name == "GardenFence" then
				fences += 1
				for _, block in model:GetChildren() do
					if block:IsA("BasePart") then
						steps += 1
						local nearest = math.huge
						for _, name in HOUSES do
							local from =
								placeOf(find(village, name)):PointToObjectSpace(block.Position)
							nearest = math.min(nearest, math.abs(from.X))
						end
						expect(nearest).toBeGreaterThan(10)
					end
				end
			end
		end
		expect(fences).toBe(6)
		expect(steps).toBe(36)
	end)
end)
