--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ChassisRunner = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ChassisRunner"
)
const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)

-- Far above anything else in the place
const GROUND = Vector3.new(0, 100, 0)
-- Studs from the car's middle to the middle of a patch of ground under a wheel
const TO_PATCH = Vector3.new(3, 0, 5)

local folder: Folder
local car: Model
local runner: ChassisRunner.ChassisRunner

-- Lays the ground under one wheel: 1 and 2 are the front ones, and the odd
-- ones are on the left.
local function layPatch(wheel: number, material: Enum.Material)
	local side = if wheel % 2 == 1 then -1 else 1
	local way = if wheel <= 2 then -1 else 1
	local patch = Instance.new("Part")
	patch.Anchored = true
	patch.Material = material
	patch.Size = Vector3.new(6, 1, 10)
	patch.Position = GROUND + TO_PATCH * Vector3.new(side, 0, way) - Vector3.new(0, 0.5, 0)
	patch.Parent = folder
end

local function getForce(): Vector3
	local block = car.PrimaryPart :: BasePart
	return (block:FindFirstChildOfClass("VectorForce") :: VectorForce).Force
end

describe("ChassisRunner", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		folder.Parent = workspace
		car = buildStandInKettu()
		car:PivotTo(CFrame.new(GROUND))
		car.Parent = folder
		runner = ChassisRunner.new(car, VehicleCatalog.Kettu)
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it("reads the material and the grip under each wheel by itself", function()
		layPatch(1, Enum.Material.Asphalt)
		layPatch(2, Enum.Material.Glacier)
		layPatch(3, Enum.Material.Ice)

		runner:Hold(1 / 60)

		local seen = {}
		for wheel, reading in runner:GetReadings().Wheels do
			seen[wheel] = {
				Material = reading.Material,
				Surface = reading.Surface,
				Grip = reading.Grip,
			}
		end
		local tyre: GripCatalog.Tyre = "Winter"
		local function getGrip(material: Enum.Material): number
			return GripCatalog.getSurface(material, nil).Grip[tyre]
		end
		expect(seen).toEqual({
			{
				Material = "Asphalt",
				Surface = "Dry asphalt",
				Grip = getGrip(Enum.Material.Asphalt),
			},
			{
				Material = "Glacier",
				Surface = "Packed snow",
				Grip = getGrip(Enum.Material.Glacier),
			},
			{
				Material = "Ice",
				Surface = "Ice",
				Grip = getGrip(Enum.Material.Ice),
			},
			{ Material = "Air", Surface = "Air", Grip = 0 },
		})
	end)

	it("carries the weight of a car that stands still", function()
		for wheel = 1, 4 do
			layPatch(wheel, Enum.Material.Asphalt)
		end

		runner:Hold(1 / 60)

		-- 840 kg are 38.27 of Roblox's units of mass, and they weigh 196.2
		-- each.
		expect(math.abs(getForce().Y - 38.27 * 196.2)).toBeLessThan(75)
	end)

	-- Each change of a parked car's force goes out to every player.
	it("leaves the forces alone when the car moves by less than a hair", function()
		for wheel = 1, 4 do
			layPatch(wheel, Enum.Material.Asphalt)
		end
		runner:Hold(1 / 60)
		local held = getForce()

		car:PivotTo(CFrame.new(GROUND + Vector3.new(0, 0.00005, 0)))
		runner:Hold(1 / 60)
		expect(getForce()).toBe(held)

		car:PivotTo(CFrame.new(GROUND + Vector3.new(0, 0.05, 0)))
		runner:Hold(1 / 60)
		expect(getForce().Y).toBeLessThan(held.Y - 50)
	end)
end)
