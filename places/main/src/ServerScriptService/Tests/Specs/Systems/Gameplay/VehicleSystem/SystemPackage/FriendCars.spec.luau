--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FriendCars = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/FriendCars"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

const PLACE = CFrame.new(3000, 900, 3000)
const FRAME = 1 / 60

local van: Model
local eyes: Vector3

local function getWheel(slot: string): CFrame
	local block = van.PrimaryPart :: BasePart
	return (block:FindFirstChild(slot) :: Motor6D).Transform
end

local function stepFor(seconds: number, driven: Model?)
	for _ = 1, math.round(seconds / FRAME) do
		FriendCars.step(eyes, driven, FRAME)
	end
end

describe("FriendCars", function()
	beforeEach(function()
		eyes = PLACE.Position
		VehicleSharedService:RegisterVehicle("Valko", VehicleCatalog.Valko)
		van = buildStandInValko()
		van:SetAttribute(VehicleSharedService.NameAttribute, "Valko")
		van:PivotTo(PLACE)
		van.Parent = workspace
		van:AddTag(VehicleSharedService.Tag)
		FriendCars.start()
	end)

	afterEach(function()
		van:Destroy()
	end)

	it("steers the wheels of a car that somebody else drives", function()
		van:SetAttribute(VehicleSharedService.SteerAttribute, 1)
		stepFor(1, nil)

		local angle = VehicleCatalog.Valko.Definition.SteerAngle
		expect(getWheel("wheel_fl").LookVector.X).toBeCloseTo(math.sin(angle), 2)
	end)

	it("rolls them as the car goes", function()
		FriendCars.step(eyes, nil, FRAME)
		van:PivotTo(PLACE * CFrame.new(0, 0, -0.5))
		FriendCars.step(eyes, nil, FRAME)

		expect(getWheel("wheel_rl").UpVector.Z).toBeLessThan(-0.1)
	end)

	it("leaves the car that this player drives alone", function()
		van:SetAttribute(VehicleSharedService.SteerAttribute, 1)
		stepFor(1, van)

		expect(getWheel("wheel_fl")).toEqual(CFrame.identity)
	end)

	it("leaves a car alone that is too far away to see", function()
		eyes += Vector3.new(0, 0, 400)
		van:SetAttribute(VehicleSharedService.SteerAttribute, 1)
		stepFor(1, nil)

		expect(getWheel("wheel_fl")).toEqual(CFrame.identity)
	end)
end)
