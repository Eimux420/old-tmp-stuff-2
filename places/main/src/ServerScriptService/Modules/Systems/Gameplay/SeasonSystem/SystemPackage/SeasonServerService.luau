--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const GroundCatalog = require("./GroundCatalog")
const SeasonGround = require("./SeasonGround")
const SeasonSharedService = require("./SeasonSharedService")
const SeasonThings = require("./SeasonThings")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const pickSpots = require("./pickSpots")

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

export type Person = {
	Body: Model,
	Humanoid: Humanoid,
	Root: BasePart,
	-- Nil for a robot
	Player: Player?,
}

-- What the turn has to know about the map.
export type Places = {
	-- Whether something at this position is on the ice or in the water
	IsOnLake: (position: Vector3) -> boolean,
	-- Where people from the lake go, on the shore of the mainland
	Shore: { CFrame },
	-- Where cars from the lake go. They stand with their pivot there.
	Yard: { CFrame },
}

-- How long the server took for the last turn, in milliseconds: to move people
-- and cars, to swap the season's things, and to restyle the ground
export type Timings = { People: number, Things: number, Ground: number }

-- Seconds before midnight that everyone on the lake gets a spot on the shore,
-- because Roblox has to load the shore for them first.
const LEAD = 10
-- Seconds that a player's device gets to stand up out of a seat: at least, and
-- at most on a slow connection
const STAND_UP = 0.3
const MOST_STAND_UP = 1
const CAR_ROOM = 12

const ATTRIBUTES = SeasonSharedService.Attributes

--[[
	Turns the year for everybody on the server (file 06, sections 2.4 and 12.2).
	Each player's device draws the fade and the new season's look by itself
	(SeasonClientService), at the server time that stands in the attributes.
]]
local Module = setmetatable({}, SeasonSharedService)
Module.__index = Module

-- A character that isn't a player's, but goes along with the turn like one.
Module.RobotTag = "SeasonRobot"
-- The attribute of a player that says where the turn has put them.
Module.SpotAttribute = "SeasonSpot"

local places: Places = {
	IsOnLake = function()
		return false
	end,
	Shore = {},
	Yard = {},
}
const movers: { (season: Season) -> () } = {}
local isTurning = false
-- The spots picked before midnight, by the body they are for
local spotOf: { [Model]: CFrame } = {}
local timings: Timings = { People = 0, Things = 0, Ground = 0 }

function Module:SetPlaces(new: Places)
	places = new
end

--[[
	Runs mover at each turn while every screen is dark, for things that move
	with the season by a rule of their own.
]]
function Module:OnLandChange(mover: (season: Season) -> ())
	table.insert(movers, mover)
end

function Module:GetTimings(): Timings
	return timings
end

function Module:IsTurning(): boolean
	return isTurning
end

local function toPerson(body: Model?, player: Player?): Person?
	local humanoid = body and body:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not (body and humanoid and root) or humanoid.Health <= 0 then
		return nil
	end
	return { Body = body, Humanoid = humanoid, Root = root, Player = player }
end

-- Every player with a living character, and every robot.
function Module:GetPeople(): { Person }
	local people: { Person } = {}
	for _, player in Players:GetPlayers() do
		local person = toPerson(player.Character, player)
		if person then
			table.insert(people, person)
		end
	end
	for _, body in CollectionService:GetTagged(Module.RobotTag) do
		local person = if body:IsA("Model") and body:IsDescendantOf(workspace)
			then toPerson(body, nil)
			else nil
		if person then
			table.insert(people, person)
		end
	end
	return people
end

function Module:GetPeopleOnLake(): { Person }
	local found: { Person } = {}
	for _, person in Module:GetPeople() do
		if places.IsOnLake(person.Root.Position) then
			table.insert(found, person)
		end
	end
	return found
end

local function waitUntil(serverTime: number)
	local left = serverTime - workspace:GetServerTimeNow()
	if left > 0 then
		task.wait(left)
	end
end

-- Picks a spot on the shore for everyone on the lake who has none yet, and
-- asks Roblox to load it for them.
local function giveSpots()
	local people: { Person } = {}
	local positions: { Vector3 } = {}
	for _, person in Module:GetPeopleOnLake() do
		if not spotOf[person.Body] then
			table.insert(people, person)
			table.insert(positions, person.Root.Position)
		end
	end
	local free: { CFrame } = {}
	for _, spot in places.Shore do
		local isFree = true
		for _, other in spotOf do
			isFree = isFree and other ~= spot
		end
		if isFree then
			table.insert(free, spot)
		end
	end
	if #free == 0 then
		-- Better two on one spot than somebody in the water
		free = places.Shore
	end
	if #free == 0 then
		return
	end
	for index, number in pickSpots(positions, free) do
		local person, spot = people[index], free[number]
		spotOf[person.Body] = spot
		local player = person.Player
		if player and workspace.StreamingEnabled then
			task.spawn(function()
				player:RequestStreamAroundAsync(spot.Position, LEAD)
			end)
		end
	end
end

local function moveCarsHome()
	local cars = VehicleServerService:GetCars()
	local free = table.clone(places.Yard)
	for _, car in cars do
		for index = #free, 1, -1 do
			if (free[index].Position - car:GetPivot().Position).Magnitude < CAR_ROOM then
				table.remove(free, index)
			end
		end
	end
	for _, car in cars do
		if not places.IsOnLake(car:GetPivot().Position) then
			-- Setting the place again, while it is dark, shows the driver where the
			-- server stopped the car.
			car:PivotTo(car:GetPivot())
			continue
		end
		local spot = table.remove(free, 1)
		if spot then
			-- A rope to a car that stays behind would yank them together.
			VehicleServerService:Untie(car)
			car:PivotTo(spot)
		else
			warn("The yard is full, so a car stays on the lake")
		end
	end
end

local function moveAshore(people: { Person })
	for _, person in people do
		local spot = spotOf[person.Body]
		if spot and person.Body.Parent then
			local lift = person.Humanoid.HipHeight + person.Root.Size.Y / 2
			person.Body:PivotTo(spot + Vector3.new(0, lift, 0))
			if person.Player then
				person.Player:SetAttribute(Module.SpotAttribute, spot.Position)
			end
		end
	end
end

local function measure(step: () -> ()): number
	local from = os.clock()
	step()
	return (os.clock() - from) * 1000
end

-- Waits until everybody is out of their seat. Who takes too long is cut loose,
-- because moving somebody in a seat would move the car with them.
local function standUpAsync(people: { Person })
	for _, person in people do
		person.Humanoid.Sit = false
	end
	-- The device of somebody in a seat puts them beside it first.
	task.wait(STAND_UP)
	local latest = os.clock() + MOST_STAND_UP - STAND_UP
	for _, person in people do
		while person.Humanoid.SeatPart and os.clock() < latest do
			task.wait()
		end
		-- Roblox can leave SeatPart set after somebody got up, and then the seat can
		-- hold another player.
		local seat = person.Humanoid.SeatPart :: Seat?
		local weld = if seat and seat.Occupant == person.Humanoid
			then seat:FindFirstChild("SeatWeld")
			else nil
		if weld then
			weld:Destroy()
		end
	end
end

-- Takes everybody and every car off the lake, dry and for free.
local function clearLakeAsync()
	standUpAsync(Module:GetPeopleOnLake())
	timings.People = measure(function()
		-- Asked only now, for those who have walked onto the lake meanwhile
		giveSpots()
		moveAshore(Module:GetPeopleOnLake())
		moveCarsHome()
	end)
end

local function changeLand(season: Season)
	timings.Ground = measure(function()
		for _, ground in GroundCatalog.List do
			workspace:SetAttribute(ATTRIBUTES.Mud .. ground.Id, nil)
		end
		SeasonGround.restyle(season)
	end)
	timings.Things = measure(function()
		workspace:SetAttribute(ATTRIBUTES.ThingCount, SeasonThings.show(season))
	end)
	for _, mover in movers do
		mover(season)
	end
	workspace:SetAttribute(ATTRIBUTES.Season, season)
end

--[[
	Sets the season without a fade, for the start of a server. Call it before
	anybody joins: each terrain slot gets its material here, for the whole year.
]]
function Module:SetSeason(season: Season)
	changeLand(season)
end

function Module:SetMud(groundId: string, level: number)
	workspace:SetAttribute(ATTRIBUTES.Mud .. groundId, level)
	SeasonGround.restyle(Module:GetSeason())
end

function Module:SetWeather(weather: Weather)
	workspace:SetAttribute(ATTRIBUTES.Weather, weather)
end

-- Holds the sky at an hour, for a test. With nil it follows the clock again.
function Module:SetHour(hour: number?)
	workspace:SetAttribute(ATTRIBUTES.Hour, hour)
end

local function turnAsync(midnight: number, turn: number)
	waitUntil(midnight - LEAD)
	-- The spots of the last turn. A slow device may have needed them until its
	-- picture came back.
	for _, player in Players:GetPlayers() do
		player:SetAttribute(Module.SpotAttribute, nil)
	end
	giveSpots()

	waitUntil(midnight)
	VehicleServerService:HoldCars()

	waitUntil(midnight + Module.FadeOut)
	-- Whatever goes wrong here, the cars have to drive again afterwards.
	local isFine, problem = xpcall(function()
		clearLakeAsync()
		changeLand(Module.other(Module:GetSeason()))
	end, debug.traceback)
	if not isFine then
		warn(`The turn of the year went wrong: {problem}`)
	end
	table.clear(spotOf)
	Module:SetWeather("Wet")
	-- Last, because the devices wait for it
	workspace:SetAttribute(ATTRIBUTES.Turn, turn)

	waitUntil(midnight + Module.Fade)
	VehicleServerService:LetGoOfCars()
	isTurning = false
end

--[[
	Turns the year once, with midnight this many seconds from now. Answers
	whether it will: one turn at a time.
]]
function Module:TurnYear(secondsLeft: number): boolean
	if isTurning then
		return false
	end
	isTurning = true
	local midnight = workspace:GetServerTimeNow() + secondsLeft
	local turn = Module:GetTurn() + 1
	workspace:SetAttribute(ATTRIBUTES.NextTurn, turn)
	workspace:SetAttribute(ATTRIBUTES.Midnight, midnight)
	task.spawn(turnAsync, midnight, turn)
	return true
end

return Module
