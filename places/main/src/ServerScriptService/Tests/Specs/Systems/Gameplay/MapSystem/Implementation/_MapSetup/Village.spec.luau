--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Ground = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Ground"
)
const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")
const Village = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Village"
)

const FLAT = Vector3.new(1, 0, 1)

local function groundAt(place: Vector3): string?
	local _, slot = Ground.read(Vector2.new(place.X, place.Z))
	local ground = GroundCatalog.getBySlot(slot)
	return if ground then ground.Id else nil
end

-- One for all specs, because each of its doors can only be there once.
const map = Instance.new("Folder")
Village.build(map)
const village = map:FindFirstChild("Village") :: Instance

describe("Village.build", function()
	it("puts a counter into the shop, which looks at whoever comes in", function()
		local shop = village:FindFirstChild("Shop") :: Model
		local floor = shop.PrimaryPart :: BasePart
		local counter = shop:FindFirstChild("Counter", true)
		assert(counter and counter:IsA("Attachment"), "no attachment called Counter")

		-- In the middle of the top of the block it is on
		local block = counter.Parent :: BasePart
		expect(counter.Position).toEqual(Vector3.new(0, block.Size.Y / 2, 0))
		-- The door is in the middle of the front.
		local door = floor.CFrame * Vector3.new(0, 0, -floor.Size.Z / 2)
		local toDoor = (door - counter.WorldPosition) * FLAT
		expect(toDoor.Magnitude).toBeGreaterThan(12)
		expect(counter.WorldCFrame.LookVector:Dot(toDoor.Unit)).toBeCloseTo(1)
	end)

	it("treads the snow down under each room, so no grass grows through its floor", function()
		for _, name in { "Shop", "House3", "House4" } do
			local floor = (village:FindFirstChild(name) :: Model).PrimaryPart :: BasePart
			for across = -0.5, 0.5, 0.1 do
				for back = -0.5, 0.5, 0.1 do
					local place = floor.CFrame * (floor.Size * Vector3.new(across, 0, back))
					expect(groundAt(place)).toBe("Lane")
				end
			end
		end
	end)

	it("has a rack for logs at the side wall of the shop, beside its back door", function()
		local floor = (village:FindFirstChild("Shop") :: Model).PrimaryPart :: BasePart
		local bed = (village:FindFirstChild("LogRack") :: Model).PrimaryPart :: BasePart
		local leaf = village:FindFirstChild("BackDoor", true) :: BasePart
		local wall = floor.Size.X / 2
		for _, part in { bed, leaf } do
			-- Along the wall, and outside it, on the side of the petrol pump
			local at = floor.CFrame:PointToObjectSpace(part.Position)
			expect(at.X).toBeLessThan(-wall)
			expect(at.X).toBeGreaterThan(-wall - 3)
			expect(math.abs(at.Z)).toBeLessThan(floor.Size.Z / 2)
			-- They look away from the shop.
			expect(part.CFrame.LookVector:Dot(-floor.CFrame.RightVector)).toBeCloseTo(1)
		end
		expect((bed.Position - leaf.Position).Magnitude).toBeLessThan(12)
	end)

	it("has a trodden way from the car park to the rack", function()
		local bed = (village:FindFirstChild("LogRack") :: Model).PrimaryPart :: BasePart
		for studs = 1, 16, 3 do
			for _, across in { -4, 0, 4 } do
				expect(groundAt(bed.CFrame * Vector3.new(across, 0, -studs))).toBe("Lane")
			end
		end
	end)

	it("has a petrol pump beside the street, which looks at it", function()
		local pump = village:FindFirstChild("PetrolPump") :: Model
		local foot = pump:GetPivot()
		local place = Vector2.new(foot.X, foot.Z)
		local street = Roads.find(place, 10)
		assert(street, "the street is near")

		-- Its foot is half as deep as this.
		expect(street.Off - street.Piece.Width / 2).toBeGreaterThan(3)
		local toStreet = street.Place - place
		expect(foot.LookVector:Dot(Vector3.new(toStreet.X, 0, toStreet.Y).Unit)).toBeCloseTo(1)
	end)

	it("has flat snow around the pump, where a van can stand", function()
		local pump = village:FindFirstChild("PetrolPump") :: Model
		for _, across in { -16, 0, 16 } do
			for _, back in { -4, 8, 20 } do
				local place = pump:GetPivot() * Vector3.new(across, 0, back)
				expect(groundAt(place)).toBe("Lane")
			end
		end
	end)

	it("has two houses that players can go into, and four that are solid", function()
		local open, solid = 0, 0
		for number = 1, 6 do
			local house = village:FindFirstChild(`House{number}`) :: Model
			if house:FindFirstChild("Walls") then
				solid += 1
			elseif house:FindFirstChildWhichIsA("PointLight", true) then
				open += 1
			end
		end
		expect(open).toBe(2)
		expect(solid).toBe(4)
	end)
end)
