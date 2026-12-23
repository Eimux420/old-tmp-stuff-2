--!strict

const Rowboat = require("./_Rowboat")
const RunState = require("./_RunState")
const SeasonServerService = require("../../SystemPackage/SeasonServerService")
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTestMap = require("../SeasonTestMap")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const Walkers = require("./_Walkers")
const movePlayerAsync = require("./_movePlayerAsync")
const sitDownAsync = require("./_sitDownAsync")

type Person = SeasonServerService.Person
type Season = SeasonSharedService.Season

export type Role = {
	-- Where they are, for a sentence such as "Robot 1 (on the ice) swims"
	Name: string,
	Place: Vector2,
	Seat: ("Car" | "Boat")?,
}

type Member = { Person: Person, Role: Role, Health: number }

export type Party = {
	Members: { Member },
	-- The car that one of them has on the ice
	Car: Model?,
}

const ROLES: { [string]: { Role } } = {
	-- Before a turn to summer. The first one is 1,100 studs from the shore.
	Winter = {
		{ Name = "far out on the ice", Place = Vector2.new(-1165, 40) },
		{ Name = "in a car on the ice", Place = Vector2.new(-220, 60), Seat = "Car" },
		{ Name = "on the ice", Place = Vector2.new(-90, -150) },
	},
	-- Before a turn to winter
	Summer = {
		{ Name = "in the rowboat", Place = Vector2.new(-130, -90), Seat = "Boat" },
		{ Name = "in the water", Place = Vector2.new(-90, -170) },
		{ Name = "far out in the water", Place = Vector2.new(-620, 200) },
	},
}
-- Everybody else waits here, on land.
const LAND = Vector2.new(58, -46)
const LAND_GAP = 9
const LAND_REACH = 5
const LAKE_REACH = 10
-- Seconds that a device has at most to load its place on the lake
const MOST_LOADING = 12
-- Studs. Wider than the beach, and the length of a car
const SHORE_WIDTH = 45
const YARD_SLACK = 13
const SAMPLE_SECONDS = 0.5

--[[
	The people whom the season test puts on the lake before a turn, and what
	has become of them after it (line 2 of the pass list).
]]
local Module = {}

-- Robots go along with a turn like players, but have no device to report.
function Module.nameOf(person: Person): string
	return if person.Player then person.Player.DisplayName else person.Body.Name
end

local function isOnLake(person: Person): boolean
	return SeasonTestMap.isOnLake(person.Root.Position)
end

local function moveAsync(person: Person, ground: Vector3)
	local lift = person.Humanoid.HipHeight + person.Root.Size.Y / 2
	local place = CFrame.new(ground + Vector3.new(0, lift + 0.5, 0))
	if person.Player then
		movePlayerAsync(person.Player, place, true)
	else
		person.Humanoid.Sit = false
		person.Body:PivotTo(place)
	end
end

local function placeInCarAsync(person: Person, car: Model, ground: Vector3)
	VehicleServerService:HoldCars()
	car:PivotTo(CFrame.lookAlong(ground, -Vector3.xAxis))
	VehicleServerService:LetGoOfCars()
	local seat = car:FindFirstChild(VehicleSharedService.DriverSeat)
	if seat and seat:IsA("Seat") then
		sitDownAsync(person.Humanoid, seat)
	end
end

local function placeInBoatAsync(person: Person, boat: Rowboat.Rowboat, place: Vector3)
	boat.Model:PivotTo(CFrame.lookAlong(place + Vector3.new(0, 0.6, 0), -Vector3.xAxis))
	sitDownAsync(person.Humanoid, boat.Seat)
	boat.RowsAlone = true
end

local function placeMemberAsync(member: Member, car: Model, boat: Rowboat.Rowboat, season: Season)
	local person, role = member.Person, member.Role
	local height = if season == "Winter" then SeasonTestMap.Ice else SeasonTestMap.Water - 1
	local ground = SeasonTestMap.toWorld(role.Place, height)
	-- Also those who get a seat, so the lake around it has come to their device
	moveAsync(person, ground)
	if role.Seat == "Car" then
		placeInCarAsync(person, car, ground)
	elseif role.Seat == "Boat" then
		placeInBoatAsync(person, boat, ground)
	end
end

--[[
	Puts the first of these people on the lake and the others on land. With
	each turn of a season they swap roles, so one player alone gets all three.
]]
function Module.placeAsync(
	run: RunState.Run,
	people: { Person },
	car: Model,
	boat: Rowboat.Rowboat
): Party
	local season: Season = SeasonSharedService:GetSeason()
	local roles = ROLES[season]
	local shift = (run.Turn - 1) // 2
	local party: Party = { Members = {}, Car = if season == "Winter" then car else nil }
	local walkers: { Walkers.Walker } = {}
	local waiting = 0

	for index, person in people do
		local home: Vector3
		if index <= #roles then
			local role = roles[(index - 1 + shift) % #roles + 1]
			local member: Member = { Person = person, Role = role, Health = person.Humanoid.Health }
			table.insert(party.Members, member)
			waiting += 1
			task.spawn(function()
				placeMemberAsync(member, car, boat, season)
				waiting -= 1
			end)
			home = SeasonTestMap.toWorld(role.Place, SeasonTestMap.Ice)
			if not role.Seat then
				table.insert(
					walkers,
					{ Humanoid = person.Humanoid, Home = home, Reach = LAKE_REACH }
				)
			end
		else
			local place = LAND + Vector2.new(0, (index - #roles - 1) * LAND_GAP)
			home = SeasonTestMap.toWorld(place, SeasonTestMap.getHeight(place))
			task.spawn(moveAsync, person, home)
			table.insert(walkers, { Humanoid = person.Humanoid, Home = home, Reach = LAND_REACH })
		end
	end
	local ends = os.clock() + MOST_LOADING
	while waiting > 0 and os.clock() < ends do
		RunState.step(run)
	end
	Walkers.set(walkers)
	return party
end

-- The player who has the car on the ice, or nil for a robot.
function Module.getDriver(party: Party): Player?
	for _, member in party.Members do
		if member.Role.Seat == "Car" then
			return member.Person.Player
		end
	end
	return nil
end

-- Makes sure, as the fade begins, that the turn has something to do.
function Module.checkOnLake(run: RunState.Run, party: Party)
	for _, member in party.Members do
		local name = Module.nameOf(member.Person)
		local isSeated = member.Person.Humanoid.SeatPart ~= nil
		run.List:Check(
			2,
			isOnLake(member.Person) and isSeated == (member.Role.Seat ~= nil),
			`turn {run.Turn}: {name} was not {member.Role.Name} as the fade began`
		)
	end
	if party.Car then
		run.List:Check(
			2,
			SeasonTestMap.isOnLake(party.Car:GetPivot().Position),
			`turn {run.Turn}: the car was not on the ice as the fade began`
		)
	end
end

local function isInYard(car: Model): boolean
	local place, yard = SeasonTestMap.toMap(car:GetPivot().Position), SeasonTestMap.Yard
	return place.X > yard.From.X - YARD_SLACK
		and place.X < yard.To.X + YARD_SLACK
		and place.Y > yard.From.Y - YARD_SLACK
		and place.Y < yard.To.Y + YARD_SLACK
end

local function isOnShore(person: Person): boolean
	local place = SeasonTestMap.toMap(person.Root.Position)
	local inland = place.X - SeasonTestMap.getShore(place.Y)
	return inland > 0 and inland < SHORE_WIDTH
end

-- The test itself lets a player leave in its third turn. Nobody can say where
-- that one stands.
local function hasLeft(person: Person): boolean
	local player = person.Player
	return player ~= nil and player.Parent == nil
end

--[[
	Watches the people from the lake and every car for some seconds, from the
	end of the fade on, and notes whether all are safe.
]]
function Module.watchAsync(run: RunState.Run, party: Party, seconds: number)
	local swam: { [string]: boolean } = {}
	local ends = os.clock() + seconds
	while os.clock() < ends do
		for _, member in party.Members do
			if not hasLeft(member.Person) and isOnLake(member.Person) then
				swam[Module.nameOf(member.Person)] = true
			end
		end
		for _, car in VehicleServerService:GetCars() do
			if SeasonTestMap.isOnLake(car:GetPivot().Position) then
				swam["A car"] = true
			end
		end
		RunState.pause(run, SAMPLE_SECONDS)
	end

	local list, turn = run.List, `turn {run.Turn}: `
	run.List:Check(2, next(swam) == nil, `{turn}{next(swam)} was on the lake after the fade`)
	for _, member in party.Members do
		local person = member.Person
		if hasLeft(person) then
			continue
		end
		local name = `{Module.nameOf(person)}, who was {member.Role.Name},`
		local isAlive = person.Body.Parent ~= nil
			and person.Humanoid.Health >= math.min(member.Health, person.Humanoid.MaxHealth)
		list:Check(2, isAlive, `{turn}{name} was hurt`)
		list:Check(2, isOnShore(person), `{turn}{name} does not stand on the shore`)
	end
	if party.Car then
		list:Check(2, isInYard(party.Car), `{turn}the car from the ice is not at the farm`)
	end
end

return Module
