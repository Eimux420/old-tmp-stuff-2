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
-- What the finished frame and the mat on the floor leave free for a door
const FREE = { Low = Vector3.new(-2.5, 0.65, 0), High = Vector3.new(2.5, 8.2, 0) }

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

-- The lowest left and the highest right corner of a piece, from the place of its house
local function cornersOf(piece: BasePart, place: CFrame): (Vector3, Vector3)
	local at = place:ToObjectSpace(piece.CFrame)
	local half = at:VectorToWorldSpace(piece.Size / 2):Abs()
	return at.Position - half, at.Position + half
end

describe("Mirja's finished shop", function()
	it("puts the shop and its snow over the plain one", function()
		local shop = find(village, "Shop")
		local place = placeOf(shop)
		expect(off("shop", "Shop", find(find(shop, "shop"), "Shop"), place)).toBeLessThan(0.01)
		expect(find(village, "shop_snow"):HasTag(SeasonSharedService.Tags.Winter.Far)).toBe(true)
		expect(village:FindFirstChild("SnowOnShop")).toBeNil()
		for _, name in { "Sign", "Porch", "CounterBlock", "Wall", "Lamp", "Floor" } do
			local block: BasePart = find(shop, name)
			expect(block:FindFirstChild("OutOfSight")).never.toBeNil()
			expect(block.CanCollide).toBe(true)
		end
	end)

	it("hangs the finished door with its foot on the plain hinge", function()
		local shop = find(village, "Shop")
		local leaf: BasePart = find(shop, "DoorLeaf")
		local door: BasePart = find(find(shop, "shop_door"), "Leaf")
		expect((door.Position - leaf.Position).Magnitude).toBeLessThan(0.1)
		expect(find(door, "BodyWeld").Part0).toBe(leaf)
	end)

	it("keeps the counter for the shop's own system, under the finished one", function()
		local shop = find(village, "Shop")
		local plain: BasePart = find(shop, "CounterBlock")
		local finished: BasePart = find(find(shop, "counter"), "Counter")
		expect((plain.Position - finished.Position).Magnitude).toBeLessThan(0.01)
		expect(plain:FindFirstChild("Counter")).never.toBeNil()
	end)

	it("lights the room from the two finished lamps", function()
		local shop = find(village, "Shop")
		local lamps, bulbs = {}, {}
		for _, piece in shop:GetDescendants() do
			if piece:IsA("PointLight") then
				table.insert(lamps, piece.Parent :: BasePart)
			elseif piece.Name == "GlowBulb" then
				table.insert(bulbs, piece)
				expect(piece.Material).toBe(Enum.Material.Neon)
			end
		end
		expect(#bulbs).toBe(2)
		expect(#lamps).toBe(2)
		for _, lamp in lamps do
			local nearest = math.huge
			for _, bulb in bulbs do
				nearest = math.min(nearest, (bulb.Position - lamp.Position).Magnitude)
			end
			expect(nearest).toBeLessThan(0.2)
		end
	end)

	it("leaves the way from the door to the counter free", function()
		local shop = find(village, "Shop")
		local place, count = placeOf(shop), 0
		for _, block in shop:GetChildren() do
			if block.Name == "ThingBlock" then
				count += 1
				local at, half = place:ToObjectSpace(block.CFrame), block.Size / 2
				local wide = math.abs(at.RightVector.X) * half.X
					+ math.abs(at.LookVector.X) * half.Z
				-- Everything stands inside the walls, and nothing on the way in.
				expect(math.abs(at.X) + wide).toBeLessThan(29.2)
				if at.Z < 5 then
					expect(math.abs(at.X) - wide).toBeGreaterThan(8)
				end
			end
		end
		expect(count).toBe(11)
	end)
end)

describe("a finished door", function()
	it.each({
		{ House = "Shop", Door = "shop_door", Mesh = "Leaf" },
		{ House = "House3", Door = "home_door", Mesh = "Door" },
		{ House = "House4", Door = "home_door", Mesh = "Door" },
	})("fills the finished doorway of $House and touches nothing", function(row)
		local house = find(village, row.House)
		local wood = find(find(house, row.Door), row.Mesh)
		local low, high = cornersOf(wood, placeOf(house))
		local lowAir, highAir = low - FREE.Low, FREE.High - high
		for _, air in { lowAir.X, lowAir.Y, highAir.X, highAir.Y } do
			expect(air).toBeGreaterThan(0)
			expect(air).toBeLessThan(0.08)
		end
	end)

	it("is matt where it is painted, and mirrors the lamp only in its glass", function()
		local shopDoor = find(find(village, "Shop"), "shop_door")
		expect(find(shopDoor, "Leaf").Material).toBe(Enum.Material.Fabric)
		expect(find(shopDoor, "Glass").Material).never.toBe(Enum.Material.Fabric)
		for _, house in { "House3", "House4" } do
			local homeDoor = find(find(village, house), "home_door")
			expect(find(homeDoor, "Door").Material).toBe(Enum.Material.Fabric)
		end
	end)

	it("has its glass on the leaf that swings, where the model maker has it", function()
		local shop = find(village, "Shop")
		local door = find(shop, "shop_door")
		local wood, glass = find(door, "Leaf") :: BasePart, find(door, "Glass") :: BasePart
		local welds = {}
		for _, thing in door:GetDescendants() do
			if thing:IsA("WeldConstraint") then
				expect(thing.Part0).toBe(find(shop, "DoorLeaf"))
				table.insert(welds, thing.Part1)
			end
		end
		expect(#welds).toBe(2)
		expect(table.find(welds, glass)).never.toBeNil()
		local made = World.models.shop_door.meshes
		local from = placeOf(shop):VectorToObjectSpace(glass.Position - wood.Position)
		for axis, name in { "X", "Y" } do
			local share = (made.Glass.middle[axis] - made.Leaf.middle[axis]) / made.Leaf.size[axis]
			expect((from :: any)[name] / (wood.Size :: any)[name]).toBeCloseTo(share, 3)
		end
	end)
end)

describe("a finished house with a room", function()
	const ROOMS = { { House = "Shop" }, { House = "House3" }, { House = "House4" } }

	it.each(ROOMS)("keeps the light of the sky out of $House, where nobody feels how", function(row)
		local house = find(village, row.House)
		local lid: BasePart = find(house, "LightLid")
		expect(lid.Transparency).toBe(0)
		expect(lid.CastShadow).toBe(true)
		expect(lid:FindFirstChild("OutOfSight")).toBeNil()
		expect(lid.CanCollide or lid.CanQuery or lid.CanTouch).toBe(false)
		local light = find(house, "Room"):GetAttribute(SeasonSharedService.RoomLightAttribute)
		expect(light).toEqual(SeasonSharedService.LampLight)
	end)

	it.each(ROOMS)("hides that between the ceiling and the roof of $House", function(row)
		local house = find(village, row.House)
		local place = placeOf(house)
		local low, high = cornersOf(find(house, "LightLid"), place)
		local ceiling = cornersOf(find(house, "Ceiling"), place)
		expect(low.Y).toBeGreaterThan(ceiling.Y)
		-- Nearly from wall to wall
		local left, right = cornersOf(find(house, "Room"), place)
		for _, gap in { low.X - left.X, right.X - high.X, low.Z - left.Z, right.Z - high.Z } do
			expect(gap).toBeGreaterThan(0)
			expect(gap).toBeLessThan(1.1)
		end
		local slabs = 0
		for _, slab in house:GetChildren() do
			if slab:IsA("BasePart") and slab.Name == "Roof" then
				slabs += 1
				for _, x in { low.X, high.X } do
					for _, z in { low.Z, high.Z } do
						local corner = place * Vector3.new(x, high.Y, z)
						local height = slab.CFrame:PointToObjectSpace(corner).Y
						expect(height).toBeLessThan(slab.Size.Y / 2)
					end
				end
			end
		end
		expect(slabs).toBe(2)
	end)

	it("is one that players can go into, and no other house has a light lid", function()
		for _, name in { "House1", "House2", "House5", "House6", "Church" } do
			expect(find(village, name):FindFirstChild("LightLid")).toBeNil()
		end
	end)
end)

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
