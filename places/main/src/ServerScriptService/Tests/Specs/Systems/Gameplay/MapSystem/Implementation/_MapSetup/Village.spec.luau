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
const Village = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Village"
)

const FLAT = Vector3.new(1, 0, 1)

local function buildVillage(): Instance
	local map = Instance.new("Folder")
	Village.build(map)
	return map:FindFirstChild("Village") :: Instance
end

describe("Village.build", function()
	it("puts a counter into the shop, which looks at whoever comes in", function()
		local shop = buildVillage():FindFirstChild("Shop") :: Model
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
		local village = buildVillage()
		for _, name in { "Shop", "House3", "House4" } do
			local floor = (village:FindFirstChild(name) :: Model).PrimaryPart :: BasePart
			for across = -0.5, 0.5, 0.1 do
				for back = -0.5, 0.5, 0.1 do
					local place = floor.CFrame * (floor.Size * Vector3.new(across, 0, back))
					local _, slot = Ground.read(Vector2.new(place.X, place.Z))
					local ground = GroundCatalog.getBySlot(slot)
					expect(ground and ground.Id).toBe("Lane")
				end
			end
		end
	end)

	it("has two houses that players can go into, and four that are solid", function()
		local village = buildVillage()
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
