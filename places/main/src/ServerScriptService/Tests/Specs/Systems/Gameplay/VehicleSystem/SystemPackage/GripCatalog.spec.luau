--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)

describe("GripCatalog", function()
	-- The materials are file 04's, section 5.8, and the grip file 01's, section
	-- 12.1.
	it.each({
		{ material = Enum.Material.Asphalt, summer = 1, winter = 0.9, studded = 0.85 },
		{ material = Enum.Material.Glacier, summer = 0.25, winter = 0.45, studded = 0.5 },
		{ material = Enum.Material.Mud, summer = 0.35, winter = 0.5, studded = 0.5 },
		{ material = Enum.Material.Snow, summer = 0.15, winter = 0.35, studded = 0.4 },
		{ material = Enum.Material.Ice, summer = 0.08, winter = 0.18, studded = 0.4 },
	})("gives each tyre the grip of the design on $material", function(row: {
		material: Enum.Material,
		summer: number,
		winter: number,
		studded: number,
	})
		local grip = GripCatalog.getSurface(row.material, nil).Grip

		expect(grip).toEqual({
			Summer = row.summer,
			Winter = row.winter,
			Studded = row.studded,
		})
	end)

	it("drives like dry asphalt on a material without a grip value", function()
		local surface = GripCatalog.getSurface(Enum.Material.Marble, nil)

		expect(surface.Name).toBe("Dry asphalt")
	end)

	it("takes the surface that a floor names over its material", function()
		local surface = GripCatalog.getSurface(Enum.Material.Concrete, "PackedSnow")

		expect(surface.Name).toBe("Packed snow")
	end)

	it("goes by the material when a floor names a surface that is not there", function()
		local surface = GripCatalog.getSurface(Enum.Material.Ice, "Custard")

		expect(surface.Name).toBe("Ice")
	end)
end)
