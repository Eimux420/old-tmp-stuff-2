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
-- The door, or the board with its letters
local other: BasePart
local paper: BasePart

-- What a player at this many studs in front of the other button gets, who looks at a
-- place
local function pick(studs: number, target: Vector3): string?
	local out = other.CFrame.LookVector
	local ground = Vector3.new(other.Position.X, FLOOR.Y, other.Position.Z) + out * studs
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
	offer("Other", other)
	offer("Paper", paper)
	local view = CFrame.lookAt(ground + EYES * Vector3.yAxis, target)
	return UseRules.choose(choices, body, view, nil)
end

local function hang(note: number)
	FarmServerService:Add({
		Id = FARM,
		PlotId = "Farm1",
		Frame = CFrame.identity,
		Model = folder,
		KettuId = `{FARM}.2`,
		VanId = `{FARM}.1`,
	})
	NotePapers.measure(FARM)
	expect(NotePapers.hang(FARM, NoteCatalog.Notes[note], function() end)).toBe(true)
	local found = workspace:FindFirstChild("HalvorsNote")
	assert(found and found:IsA("BasePart"), "the paper hangs in the world")
	paper = found
end

local function newPart(name: string, size: Vector3, height: number, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = FLOOR + height * Vector3.yAxis
	part.Parent = parent
	return part
end

beforeEach(function()
	folder = Instance.new("Folder")
	folder.Parent = workspace
end)

afterEach(function()
	NotePapers.forget(FARM)
	FarmServerService:Remove(FARM)
	folder:Destroy()
end)

describe("The paper beside the house door", function()
	beforeEach(function()
		const house = Instance.new("Model")
		house.Name = "House"
		house.Parent = folder
		const size = buildHouse.Leaf.Size
		other = newPart("DoorLeaf", size, size.Y / 2, house)
		hang(1)
	end)

	it("never takes the button from somebody who walks up to the door", function()
		for studs = 9, 2, -0.5 do
			local picked = pick(studs, other.Position)
			expect({ studs, picked == "Paper" } :: { any }).toEqual({ studs, false } :: { any })
		end
		expect(pick(6, other.Position)).toBe("Other")
		expect(pick(3, other.Position)).toBe("Other")
	end)

	it("leaves the door to somebody who looks between the two", function()
		local between = other.Position:Lerp(paper.Position, 0.5)

		expect(pick(6, between)).toBe("Other")
		expect(pick(4, between)).toBe("Other")
	end)

	it("can be read by somebody who looks at it", function()
		expect(pick(5, paper.Position)).toBe("Paper")
		expect(pick(3, paper.Position)).toBe("Paper")
	end)
end)

describe("The paper on the job board", function()
	beforeEach(function()
		const board = Instance.new("Model")
		board.Name = "JobBoard"
		other = newPart("Cork", Vector3.new(10, 5, 0.4), 5, board)
		board.PrimaryPart = other
		board.Parent = folder
		hang(4)
	end)

	it("leaves the letters to somebody who looks at the board", function()
		for studs = 7, 3, -1 do
			expect({ studs, pick(studs, other.Position) } :: { any }).toEqual(
				{ studs, "Other" } :: { any }
			)
		end
	end)

	it("can be read by somebody who looks at it", function()
		for studs = 6, 3, -1 do
			expect({ studs, pick(studs, paper.Position) } :: { any }).toEqual(
				{ studs, "Paper" } :: { any }
			)
		end
	end)
end)
