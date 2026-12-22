--!strict

const MaterialService = game:GetService("MaterialService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)

const Material = Enum.Material
-- Measured on a Roblox server: the ones that stand as high as they are written.
const SMOOTH = {
	Material.Asphalt,
	Material.Glacier,
	Material.Grass,
	Material.Ground,
	Material.LeafyGrass,
	Material.Limestone,
	Material.Mud,
	Material.Pavement,
	Material.Salt,
	Material.Sand,
	Material.Sandstone,
	Material.Snow,
}

local function look(id: string, season: any, mud: number): GroundCatalog.Look
	local ground = GroundCatalog.getById(id)
	assert(ground, `{id} is no ground`)
	return GroundCatalog.getLook(ground, season, mud)
end

describe("GroundCatalog", function()
	it("gives each ground two free terrain slots of its own", function()
		local isTaken: { [number]: boolean } = {}
		for _, ground in GroundCatalog.List do
			for _, slot in { ground.Slot, GroundCatalog.getNextSlot(ground) } do
				expect(slot).toBeGreaterThanOrEqual(23)
				expect(slot).toBeLessThanOrEqual(63)
				expect(isTaken[slot]).toBeNil()
				isTaken[slot] = true
			end
		end
	end)

	it("names a surface that the wheels know, in both seasons and each mud", function()
		for _, ground in GroundCatalog.List do
			for _, season in { "Winter", "Summer" } do
				for mud = 0, 3 do
					local surface = look(ground.Id, season, mud).Surface

					expect(GripCatalog.Surfaces[surface]).toBeDefined()
				end
			end
		end
	end)

	it("is made of smooth materials, so the ground stands as high as the map says", function()
		for _, ground in GroundCatalog.List do
			expect(SMOOTH).toContain(ground.Material)
		end
	end)

	it("is drawn with variants that the place has, each made for the ground's material", function()
		local wrong: { string } = {}
		for _, ground in GroundCatalog.List do
			for _, season in { "Winter", "Summer" } do
				local name = look(ground.Id, season, 0).Variant
				local variant = name and MaterialService:FindFirstChild(name)
				local isRight = not name
					or variant ~= nil
						and variant:IsA("MaterialVariant")
						and variant.BaseMaterial == ground.Material
				if not isRight then
					table.insert(wrong, `{ground.Id}: {name}`)
				end
			end
		end

		expect(wrong).toEqual({})
	end)

	it("is drawn without pictures, so Studio has nothing to store in an account", function()
		local withPictures: { string } = {}
		for _, variant in MaterialService:GetDescendants() do
			if variant:IsA("MaterialVariant") then
				const PICTURES = {
					variant.ColorMap,
					variant.NormalMap,
					variant.RoughnessMap,
					variant.MetalnessMap,
				}
				if table.concat(PICTURES) ~= "" then
					table.insert(withPictures, variant.Name)
				end
			end
		end

		expect(withPictures).toEqual({})
	end)

	it("turns a lane from packed snow to gravel", function()
		expect(look("Lane", "Winter", 0).Surface).toBe("PackedSnow")
		expect(look("Lane", "Summer", 0).Surface).toBe("Gravel")
	end)

	it("lets mud lie in summer only", function()
		expect(look("MuddyLane", "Summer", 3).Surface).toBe("Mud3")
		expect(look("MuddyLane", "Winter", 3).Surface).toBe("PackedSnow")
	end)
end)
