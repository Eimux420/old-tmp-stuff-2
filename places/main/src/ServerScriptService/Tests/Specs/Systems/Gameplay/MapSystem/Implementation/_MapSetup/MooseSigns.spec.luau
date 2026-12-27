--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Signs = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/Implementation/_MapSetup/_Signs"
)

describe("the moose signs", function()
	local land: Folder

	afterEach(function()
		land:Destroy()
	end)

	it("carry the tag by which a player's device finds them", function()
		land = Instance.new("Folder")
		Signs.build(land)

		local count = 0
		for _, thing in land:GetDescendants() do
			if thing.Name == "sign_moose" and thing:IsA("Model") then
				expect(thing:HasTag(MapSharedService.MooseSignTag)).toBe(true)
				count += 1
			end
		end
		expect(count).toBe(2 * #MapCatalog.MooseCrossings)
	end)
end)
