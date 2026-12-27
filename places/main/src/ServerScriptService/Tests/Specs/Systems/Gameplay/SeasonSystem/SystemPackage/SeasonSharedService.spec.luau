--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)

-- Up in the air, away from everything the open place holds.
const PLACE = CFrame.new(4000, 900, 4000) * CFrame.Angles(0, 0.7, 0)
const SIZE = Vector3.new(30, 12, 20)

local room: Part?

afterEach(function()
	if room then
		room:Destroy()
		room = nil
	end
end)

local function buildRoom()
	local part = Instance.new("Part")
	part.Anchored = true
	part.Size = SIZE
	part.CFrame = PLACE
	part:AddTag(SeasonSharedService.RoomTag)
	part.Parent = workspace
	room = part
end

local function isIndoors(x: number, y: number, z: number): boolean
	return SeasonSharedService:IsIndoors(PLACE * Vector3.new(x, y, z))
end

local function getRoomLight(x: number, y: number, z: number): Color3?
	return SeasonSharedService:GetRoomLight(PLACE * Vector3.new(x, y, z))
end

describe("SeasonSharedService:IsIndoors", function()
	it("is true in a room, up to its corners", function()
		buildRoom()
		expect(isIndoors(0, 0, 0)).toBe(true)
		expect(isIndoors(14.9, 5.9, -9.9)).toBe(true)
	end)

	it("is false beside a room and on its roof", function()
		buildRoom()
		expect(isIndoors(15.1, 0, 0)).toBe(false)
		expect(isIndoors(0, 6.1, 0)).toBe(false)
		expect(isIndoors(0, 0, -10.1)).toBe(false)
	end)

	it("is false where no room is", function()
		expect(isIndoors(0, 0, 0)).toBe(false)
	end)
end)

describe("SeasonSharedService:GetRoomLight", function()
	it("is the room's own light in there, and nothing outside", function()
		buildRoom()
		local part = room :: Part
		part:SetAttribute(SeasonSharedService.RoomLightAttribute, Color3.new(1, 0.5, 0.25))
		expect(getRoomLight(0, 0, 0)).toEqual(Color3.new(1, 0.5, 0.25))
		expect(getRoomLight(15.1, 0, 0)).toBeNil()
	end)

	it("begins inside the walls, so nobody has it in front of the shut door", function()
		buildRoom()
		local part = room :: Part
		part:SetAttribute(SeasonSharedService.RoomLightAttribute, Color3.new(1, 0.5, 0.25))
		-- Pressed against the outside of the door, and against the wallpaper
		expect(getRoomLight(0, 0, -9.8)).toBeNil()
		expect(getRoomLight(0, 0, -9.2)).toEqual(Color3.new(1, 0.5, 0.25))
		expect(getRoomLight(14.8, 0, 0)).toBeNil()
		expect(getRoomLight(14.2, 5.9, 0)).toEqual(Color3.new(1, 0.5, 0.25))
	end)

	it("is nothing in a room that has none", function()
		buildRoom()
		expect(getRoomLight(0, 0, 0)).toBeNil()
	end)
end)
