--!strict

const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const GroundCatalog = require("../../SystemPackage/GroundCatalog")
const Places = require("./_Places")
const RunState = require("./_RunState")
const SeasonReport = require("../SeasonReport")
const SeasonServerService = require("../../SystemPackage/SeasonServerService")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTest = require("../SeasonTest")
const SeasonTestMap = require("../SeasonTestMap")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const sitDownAsync = require("./_sitDownAsync")

-- Seconds
const HOLD = 0.1
const MOST_LOADING = 10
const MOST_RIDE = 6
-- The driver's device moves the car for a moment after they got out.
const HAND_OVER = 1.5

const CAR_SLACK = 4
const MUDDY = "MuddyLane"
const MOST_MUD = 3
const ICE_RIDE = { Place = Vector2.new(-220, 60), Way = -Vector2.xAxis }

type Season = SeasonSharedService.Season
type Names = { [string]: boolean }

--[[
	Rolls the test's car over every kind of ground, with a player at its wheel,
	and compares what the wheels felt with the plan (line 4 of the pass list).
]]
local Module = {}

local function nameOf(surface: string): string
	local found = GripCatalog.Surfaces[surface]
	assert(found, "Every ground and every sheet of ice names a surface")
	return found.Name
end

local function isAsExpected(felt: string, expected: Names): boolean
	local names = SeasonReport.split(felt)
	for _, name in names do
		if not expected[name] then
			return false
		end
	end
	return #names > 0
end

local function rideAsync(
	run: RunState.Run,
	driver: Player,
	car: Model,
	start: CFrame,
	expected: Names,
	where: string
)
	if workspace.StreamingEnabled then
		driver:RequestStreamAroundAsync(start.Position, MOST_LOADING)
	end
	VehicleServerService:HoldCars()
	car:PivotTo(start)
	task.wait(HOLD)
	VehicleServerService:LetGoOfCars()
	run.Rides += 1
	driver:SetAttribute(SeasonTest.Ride, run.Rides)
	local report = RunState.waitForReportAsync(run, driver, "Wheels", run.Rides, MOST_RIDE)
	local felt = if report then report.Text else ""
	local wanted: { string } = {}
	for name in expected do
		table.insert(wanted, name)
	end
	run.List:Check(
		4,
		isAsExpected(felt, expected),
		`turn {run.Turn}, {where}: the wheels felt "{felt}" on "{SeasonReport.join(wanted)}"`
	)
end

-- Rides on the ice before a turn, with the player who sits in the car there.
function Module.rideOnIceAsync(run: RunState.Run, driver: Player, car: Model)
	local expected: Names = {}
	for ahead = -4, Places.Roll + 8, 4 do
		local place = ICE_RIDE.Place + ahead * ICE_RIDE.Way
		local hit = workspace:Raycast(
			SeasonTestMap.toWorld(place, SeasonTestMap.Ice + 1),
			Vector3.new(0, -3, 0),
			RaycastParams.new()
		)
		local surface = hit and hit.Instance:GetAttribute("Surface")
		if typeof(surface) == "string" then
			expected[nameOf(surface)] = true
		end
	end
	local way = Vector3.new(ICE_RIDE.Way.X, 0, ICE_RIDE.Way.Y)
	local start = CFrame.lookAlong(SeasonTestMap.toWorld(ICE_RIDE.Place, SeasonTestMap.Ice), way)
	rideAsync(run, driver, car, start, expected, "on the ice")
end

local function getInAsync(driver: Player, car: Model): boolean
	local seat = car:FindFirstChild(VehicleSharedService.DriverSeat)
	local character = driver.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and seat ~= nil and seat:IsA("Seat") and sitDownAsync(humanoid, seat)
end

local function bringHomeAsync(run: RunState.Run, driver: Player, car: Model, home: CFrame)
	VehicleServerService:HoldCars()
	car:PivotTo(home)
	local character = driver.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
	RunState.pause(run, HAND_OVER)
	VehicleServerService:LetGoOfCars()
	RunState.pause(run, HAND_OVER)
	local away = (car:GetPivot().Position - home.Position).Magnitude
	run.List:Check(4, away < CAR_SLACK, `turn {run.Turn}: the car did not come home from its ride`)
end

--[[
	Rides over every kind of ground of the season, and over the muddy lane once
	for each level of mud. The driver gets out at the end, and the car goes
	back to where it stood.
]]
function Module.rideAllAsync(run: RunState.Run, driver: Player, car: Model)
	local home = car:GetPivot()
	if not getInAsync(driver, car) then
		run.List:Check(4, false, `turn {run.Turn}: {driver.DisplayName} did not get into the car`)
		return
	end
	local season: Season = SeasonServerService:GetSeason()
	for _, ride in Places.getRides() do
		local ground = GroundCatalog.getById(ride.Ground)
		assert(ground, "Every ride names a ground")
		for mud = 0, if season == "Summer" and ride.Ground == MUDDY then MOST_MUD else 0 do
			if ride.Ground == MUDDY then
				SeasonServerService:SetMud(MUDDY, mud)
			end
			local look = GroundCatalog.getLook(ground, season, mud)
			rideAsync(
				run,
				driver,
				car,
				Places.getRideStart(ride),
				{ [nameOf(look.Surface)] = true },
				if mud > 0 then `{ride.Ground} with mud {mud}` else ride.Ground
			)
		end
	end
	SeasonServerService:SetMud(MUDDY, 0)
	bringHomeAsync(run, driver, car, home)
end

return Module
