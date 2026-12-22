--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TestVan = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineSetup/TestVan"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)
const standBeside = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/standBeside"
)

-- Far above anything else in the place
const GROUND = CFrame.new(0, 300, 0)
-- Studs from the middle of a car to a wall right beside it
const TO_WALL = 5
-- Studs from the middle of a car that are outside it, to the side and up
const OUTSIDE = 4.5
const ON_TOP = 7

local folder: Folder
local humanoid: Humanoid
local root: Part

local function addWall(x: number)
	local wall = Instance.new("Part")
	wall.Anchored = true
	wall.Size = Vector3.new(1, 20, 20)
	wall.CFrame = GROUND * CFrame.new(x, 10, 0)
	wall.Parent = folder
end

local function addKettu(): Model
	local car = buildStandInKettu()
	car:PivotTo(GROUND)
	car.Parent = folder
	return car
end

local function addVan(): Model
	local van = TestVan.build(GROUND)
	van.Parent = folder
	return van
end

-- Where a player comes to stand who gets out of this seat.
local function getOut(car: Model, seat: string): string
	standBeside(humanoid, car:FindFirstChild(seat) :: Seat)
	local place = GROUND:PointToObjectSpace(root.Position)
	if place.Y > ON_TOP then
		return "on top"
	elseif math.abs(place.X) < OUTSIDE then
		return "inside"
	end
	return if place.X < 0 then "on the left" else "on the right"
end

describe("standBeside", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		folder.Parent = workspace
		local character = Instance.new("Model")
		root = Instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.Parent = character
		character.PrimaryPart = root
		humanoid = Instance.new("Humanoid")
		humanoid.Parent = character
		character.Parent = folder
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it.each({
		{ Seat = "DriverSeat", Place = "on the left" },
		{ Seat = "PassengerSeat", Place = "on the right" },
	})("puts somebody from the $Seat $Place of the Kettu", function(row)
		expect(getOut(addKettu(), row.Seat)).toBe(row.Place)
	end)

	it("takes the other side when a wall is in the way", function()
		addWall(-TO_WALL)

		expect(getOut(addKettu(), "DriverSeat")).toBe("on the right")
	end)

	it("puts them on top when both sides have a wall", function()
		addWall(-TO_WALL)
		addWall(TO_WALL)

		expect(getOut(addKettu(), "DriverSeat")).toBe("on top")
	end)

	it("puts the van's driver beside their door", function()
		local van = addVan()

		local place = getOut(van, "DriverSeat")

		local seat = van:FindFirstChild("DriverSeat") :: Seat
		local along = GROUND:VectorToObjectSpace(root.Position - seat.Position).Z
		expect(place).toBe("on the left")
		expect(math.abs(along)).toBeLessThan(2)
	end)

	it("takes the van's other side when a wall is at the driver's door", function()
		addWall(-TO_WALL)

		expect(getOut(addVan(), "DriverSeat")).toBe("on the right")
	end)
end)
