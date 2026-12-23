--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)
const NotePapers = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/Implementation/NotePapers"
)
const UseRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseRules")
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)
const buildHouse = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/buildHouse"
)

const USE = UseSharedService.UseAttributes
const FARM = "spec"
-- High up, away from everything that stands in a place
const FLOOR = Vector3.new(0, 2000, 0)
const BODY, EYES = 3, 4.5

local folder: Folder
local leaf: Part
local paper: BasePart

-- What a player at this many studs in front of the door gets, who looks at a place
local function pick(studs: number, target: Vector3): string?
	local out = leaf.CFrame.LookVector
	local ground = Vector3.new(leaf.Position.X, FLOOR.Y, leaf.Position.Z) + out * studs
	local body = ground + BODY * Vector3.yAxis
	local choices: { UseRules.Choice } = {}
	local function offer(key: string, place: BasePart)
		local reach = place:GetAttribute(USE.Reach) :: number?
		if UseSharedService.isInReach(place, body, reach or UseSharedService.Reach) then
			table.insert(choices, {
				Key = key,
				At = UseSharedService.positionOf(place),
				Weight = place:GetAttribute(USE.Weight) :: number?,
				Group = nil,
			})
		end
	end
	offer("Door", leaf)
	offer("Paper", paper)
	local view = CFrame.lookAt(ground + EYES * Vector3.yAxis, target)
	return UseRules.choose(choices, body, view, nil)
end

describe("The paper beside the house door", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		folder.Parent = workspace
		local house = Instance.new("Model")
		house.Name = "House"
		leaf = Instance.new("Part")
		leaf.Name = "DoorLeaf"
		leaf.Anchored = true
		leaf.Size = buildHouse.Leaf.Size
		leaf.Position = FLOOR + leaf.Size.Y / 2 * Vector3.yAxis
		leaf.Parent = house
		house.Parent = folder
		FarmServerService:Add({
			Id = FARM,
			PlotId = "Farm1",
			Frame = CFrame.identity,
			Model = folder,
			KettuId = `{FARM}.2`,
			VanId = `{FARM}.1`,
		})
		NotePapers.measure(FARM)
		expect(NotePapers.hang(FARM, NoteCatalog.Notes[1], function() end)).toBe(true)
		local found = workspace:FindFirstChild("HalvorsNote")
		assert(found and found:IsA("BasePart"), "the paper hangs in the world")
		paper = found
	end)

	afterEach(function()
		NotePapers.forget(FARM)
		FarmServerService:Remove(FARM)
		folder:Destroy()
	end)

	it("never takes the button from somebody who walks up to the door", function()
		for studs = 9, 2, -0.5 do
			local picked = pick(studs, leaf.Position)
			expect({ studs, picked == "Paper" } :: { any }).toEqual({ studs, false } :: { any })
		end
		expect(pick(6, leaf.Position)).toBe("Door")
		expect(pick(3, leaf.Position)).toBe("Door")
	end)

	it("leaves the door to somebody who looks between the two", function()
		local between = leaf.Position:Lerp(paper.Position, 0.5)

		expect(pick(6, between)).toBe("Door")
		expect(pick(4, between)).toBe("Door")
	end)

	it("can be read by somebody who looks at it", function()
		expect(pick(5, paper.Position)).toBe("Paper")
		expect(pick(3, paper.Position)).toBe("Paper")
	end)
end)
