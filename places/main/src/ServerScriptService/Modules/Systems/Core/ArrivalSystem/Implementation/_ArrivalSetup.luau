--!strict

const Players = game:GetService("Players")

const FarmArrival = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/Arrival"
)
const ArrivalRules = require("../SystemPackage/ArrivalRules")
const ArrivalServerService = require("../SystemPackage/ArrivalServerService")
const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const NoteCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/NoteCatalog"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const StoryServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/StoryServerService"
)
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const pickSeat = require("./pickSeat")
const ridersOf =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/ridersOf")

type Farm = FarmServerService.Farm
type Spot = ArrivalServerService.Spot

-- Studs from its place that the van still counts as waiting at the gate
const AT_GATE = 10
-- From the floor to the middle of a standing body
const STANDING = 3
-- From the middle of a bed to somebody who stands at its foot
const FOOT_OF_BED = CFrame.new(0, 0, -5.2)
-- Studs between two players who share a bed, or who come at the gate
const BESIDE = 2.5
-- How many stand side by side at the gate before the next row, away from the van
const GATE_ROW = 4

--[[
	Tells ArrivalServerService about the farm, its van and its beds.
]]
local Module = {}

const owners: { [string]: Player? } = {}

-- An owner who is back early waits for the farm from their record. What still
-- stands there is only a copy, and goes in a moment.
local function homeOf(player: Player): Farm?
	local farm = FarmServerService:GetFarmOf(player)
	local isCopy = farm ~= nil
		and farm.Id == ThingId.farmOfPlayer(player.UserId)
		and SaveServerService:HasLeft(farm.Id)
	return if isCopy then nil else farm
end

local function findSeat(farm: Farm, isDriver: boolean): Seat?
	local van = VehicleServerService:Find(farm.VanId)
	return if van then pickSeat(van, isDriver) else nil
end

local function isVanAtGate(farm: Farm): boolean
	local van = VehicleServerService:Find(farm.VanId)
	if van == nil then
		return false
	end
	local stands = van:GetPivot().Position
	for _, wanted in FarmLayout.VanPlaces do
		local place = (farm.Frame * wanted).Position
		if ((stands - place) * Vector3.new(1, 0, 1)).Magnitude < AT_GATE then
			return true
		end
	end
	return false
end

local function readFacts(player: Player, hadBody: boolean): ArrivalRules.Facts
	local farm = homeOf(player)
	local story = if farm then StoryServerService:GetStory(farm.Id) else nil
	return {
		IsFarmReady = farm ~= nil,
		HadBody = hadBody,
		WasStoveLit = story ~= nil and story.facts[NoteCatalog.Stove] == true,
		IsOwner = farm ~= nil and owners[farm.Id] == player,
		IsVanAtGate = farm ~= nil and isVanAtGate(farm),
		IsDriverSeatFree = farm ~= nil and findSeat(farm, true) ~= nil,
		IsPassengerSeatFree = farm ~= nil and findSeat(farm, false) ~= nil,
	}
end

local function findBed(farm: Farm, number: number): Spot?
	local house = FarmServerService:Find(farm.Id, "House")
	local floor = if house then house.PrimaryPart else nil
	if floor == nil then
		return nil
	end
	local bed, before = ArrivalRules.bedOf(number, #FarmLayout.Beds)
	-- Whoever shares a bed stands one step farther into the room.
	local foot = farm.Frame
		* FarmLayout.House
		* FarmLayout.Beds[bed]
		* FOOT_OF_BED
		* CFrame.new(0, 0, -BESIDE * before)
	local height = floor.Position.Y + floor.Size.Y / 2 + STANDING
	return { At = foot + (height - foot.Y) * Vector3.yAxis }
end

local function findSpot(player: Player, place: ArrivalRules.Place, number: number): Spot?
	local farm = homeOf(player)
	if farm == nil then
		return nil
	elseif place == "Bed" then
		return findBed(farm, number)
	elseif place == "Gate" then
		local across, back = (number - 1) % GATE_ROW, (number - 1) // GATE_ROW
		local beside = CFrame.new(-across * BESIDE, 0, back * BESIDE)
		local gate = FarmArrival.standOnGround(farm.Frame, FarmLayout.Spawn * beside)
		return { At = gate + STANDING * Vector3.yAxis }
	end
	local seat = findSeat(farm, place == "Driver")
	return if seat then { At = seat.CFrame + STANDING * Vector3.yAxis, Seat = seat } else nil
end

function Module:Init()
	ArrivalServerService:Use({
		ReadFacts = readFacts,
		FindSpot = findSpot,
		SitDown = function(seat: Seat, humanoid: Humanoid)
			VehicleServerService:LetIn(seat, humanoid)
			seat:Sit(humanoid)
		end,
	})
	SaveServerService.FarmOpened:Connect(function(farmId: string, owner: Player)
		owners[farmId] = owner
	end)
	SaveServerService.FarmClosed:Connect(function(farmId: string)
		owners[farmId] = nil
	end)
	FarmServerService.Gone:Connect(function(farmId: string)
		local riders = ridersOf(farmId)
		for _, player in Players:GetPlayers() do
			-- Whose home still stands stays where they are, unless they sit in a car
			-- that goes with the farm.
			if homeOf(player) == nil or table.find(riders, player) then
				ArrivalServerService:StartAgain(player)
			end
		end
	end)
end

return Module
