--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DirtLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/DirtSystem/SystemPackage/DirtLayout"
)

local fixtureFolder: Folder? = nil

local function makeBox(cframe: CFrame, size: Vector3): Part
	local folder = Instance.new("Folder")
	folder.Name = "DirtLayoutSpecFixture"
	folder.Parent = workspace
	fixtureFolder = folder

	local box = Instance.new("Part")
	box.Anchored = true
	box.Size = size
	box.CFrame = cframe
	box.Parent = folder
	return box
end

local function getFaceName(normal: Vector3, frame: CFrame): string
	local faces = {
		{ Name = "Top", Direction = frame.UpVector },
		{ Name = "Bottom", Direction = -frame.UpVector },
		{ Name = "Right", Direction = frame.RightVector },
		{ Name = "Left", Direction = -frame.RightVector },
		{ Name = "Back", Direction = -frame.LookVector },
		{ Name = "Front", Direction = frame.LookVector },
	}
	for _, face in faces do
		if normal:Dot(face.Direction) > 0.9 then
			return face.Name
		end
	end
	return "Slanted"
end

describe("DirtLayout", function()
	afterEach(function()
		if fixtureFolder then
			fixtureFolder:Destroy()
			fixtureFolder = nil
		end
	end)

	it("covers the top and four sides of a box, never its bottom, one cell per spot", function()
		local frame = CFrame.new(500, 50, 500) * CFrame.Angles(0, math.rad(30), 0)
		local box = makeBox(frame, Vector3.new(4, 2, 6))

		local cells = DirtLayout.build({ box }, frame, 1)

		local facesCovered: { [string]: boolean } = {}
		local cellsBySpot: { [Vector3]: boolean } = {}
		local doubledSpots: { Vector3 } = {}
		for _, cell in cells do
			facesCovered[getFaceName(cell.Normal, frame)] = true
			local spot = (cell.Position * 100):Floor()
			if cellsBySpot[spot] then
				table.insert(doubledSpots, cell.Position)
			end
			cellsBySpot[spot] = true
		end
		expect(facesCovered).toEqual({
			Top = true,
			Right = true,
			Left = true,
			Back = true,
			Front = true,
		})
		expect(doubledSpots).toEqual({})
	end)
end)
