--!strict

const Players = game:GetService("Players")

const BedPlaces = require("./BedPlaces")
const ClockServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
)
const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const HomeServerService = require("../SystemPackage/HomeServerService")
const HouseRules = require("../SystemPackage/HouseRules")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)
const SleepRules = require("../SystemPackage/SleepRules")
const SleepSigns = require("./SleepSigns")
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const bringPlayerAsync = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/bringPlayerAsync"
)

--[[
	Makes the beds of every farm places to sleep. Whoever lies down waits until everybody
	on the server lies in a bed. Then the night goes by at once: for the clock, for the
	houses with their stoves, and for the bodies in the beds.
]]
local Module = {}

type Sleeper = {
	FarmId: string,
	Bed: number,
	Seat: Seat,
	-- What they read now
	Words: string?,
}

-- Seconds that everybody lies there before it gets dark
const LIE = 2
-- Seconds until every screen is dark, and that it stays so once the night is over
const GET_DARK, STAY_DARK = 1.5, 2.5
const WARNING = "sleep"
const NEWS_SECONDS = 8
-- What the button says, and the middle of the bed from the seat, in the mattress, because
-- the button floats over its place. Behind the seat is down.
const SLEEP, BUTTON = "Sleep", Vector3.new(0, 0.8, 1)

const sleepers: { [Player]: Sleeper? } = {}
-- Seconds since the last one lay down
local calm = 0
local isNightPassing = false

local function useId(farmId: string, bed: number): string
	return `{farmId}:Bed{bed}`
end

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function forget(player: Player)
	sleepers[player] = nil
	if player.Parent then
		HudServerService:EndWarning(player, WARNING)
	end
end

local function lieDown(player: Player, sleeper: Sleeper, humanoid: Humanoid)
	sleepers[player] = sleeper
	sleeper.Seat:Sit(humanoid)
	for _, other in Players:GetPlayers() do
		if sleepers[other] == nil then
			local words = `{player.DisplayName} is in bed. The night goes by when everybody sleeps.`
			HudServerService:Warn(other, WARNING, "News", words, NEWS_SECONDS)
		end
	end
end

local function onUseBed(player: Player, farmId: string, bed: number, seat: Seat)
	local humanoid, house = humanoidOf(player), HomeServerService:GetHouse(farmId)
	if humanoid == nil or house == nil or isNightPassing then
		return
	end
	local isTaken = seat.Occupant ~= nil
	local no = SleepRules.refuse(ClockServerService:GetMoment(), house.Air, isTaken)
	if no then
		HudServerService:Refuse(player, no)
	else
		lieDown(player, { FarmId = farmId, Bed = bed, Seat = seat }, humanoid)
	end
end

-- Roblox's own way of sitting holds a sleeper. So a jump gets them up on every device,
-- and everybody sees them lie there. Nobody lies down by walking into it.
local function addSeat(house: Model, at: CFrame, getUpAt: CFrame): Seat
	local seat = Instance.new("Seat")
	seat.Name = "SleepingPlace"
	seat.Size = Vector3.new(1.4, 0.2, 1.4)
	seat.CFrame = at
	seat.Anchored = true
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false
	seat.CanQuery = false
	seat:SetAttribute(SleepSigns.GetUpAt, getUpAt)
	seat.Parent = house
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		for player, sleeper in sleepers :: { [Player]: Sleeper } do
			if sleeper.Seat == seat and seat.Occupant == nil then
				forget(player)
			end
		end
	end)
	return seat
end

local function open(farmId: string)
	local farm, house = FarmServerService:GetFarm(farmId), FarmServerService:Find(farmId, "House")
	for bed in FarmLayout.Beds do
		local at = if farm then BedPlaces.lying(farm, bed) else nil
		local getUpAt = if farm then BedPlaces.standing(farm, bed, 0) else nil
		if house and at and getUpAt then
			local seat = addSeat(house, at, getUpAt)
			local button = Instance.new("Attachment")
			button.Name = "Sleep"
			button.Position = BUTTON
			button.Parent = seat
			UseServerService:Add({
				Id = useId(farmId, bed),
				At = button,
				Text = SLEEP,
				FarmId = farmId,
				OnUse = function(player: Player)
					onUseBed(player, farmId, bed, seat)
				end,
			})
		end
	end
end

local function close(farmId: string)
	for bed in FarmLayout.Beds do
		UseServerService:Remove(useId(farmId, bed))
	end
	for player, sleeper in sleepers :: { [Player]: Sleeper } do
		if sleeper.FarmId == farmId then
			forget(player)
		end
	end
end

-- Puts somebody at the foot of the bed they slept in.
local function getUpAsync(player: Player, sleeper: Sleeper)
	local farm = FarmServerService:GetFarm(sleeper.FarmId)
	local place = if farm then BedPlaces.standing(farm, sleeper.Bed, 0) else nil
	if place then
		-- It fails for a player who leaves meanwhile.
		pcall(bringPlayerAsync, player, place)
	end
end

local function passNightAsync()
	isNightPassing = true
	local asleep = table.clone(sleepers) :: { [Player]: Sleeper }
	for player in asleep do
		player:SetAttribute(SleepSigns.Asleep, true)
	end
	task.wait(GET_DARK)
	-- Nothing waits from here until the clock is moved, so all get the same night.
	local now = ClockServerService:GetMoment()
	local morning = SleepRules.wakingTime(now)
	local airs = HomeServerService:PassTime(now, morning)
	for player, sleeper in asleep do
		SurvivalServerService:Sleep(player, airs[sleeper.FarmId] or {})
		task.spawn(getUpAsync, player, sleeper)
	end
	if morning > now then
		ClockServerService:MoveTo(SleepRules.Morning)
	end
	task.wait(STAY_DARK)
	for player in asleep do
		player:SetAttribute(SleepSigns.Asleep, nil)
	end
	isNightPassing = false
end

-- Tells everybody in bed how many are still awake. Answers whether nobody is.
local function countSleepers(): boolean
	local everybody, inBed = Players:GetPlayers(), 0
	for _, player in everybody do
		if sleepers[player] then
			inBed += 1
		end
	end
	local words = SleepRules.waitingWords(inBed, #everybody)
	for player, sleeper in sleepers :: { [Player]: Sleeper } do
		if sleeper.Words ~= words then
			sleeper.Words = words
			if words then
				HudServerService:Warn(player, WARNING, "News", words)
			else
				HudServerService:EndWarning(player, WARNING)
			end
		end
	end
	return inBed > 0 and words == nil
end

-- Says on the beds of every farm whether its stove is out.
local function showNotes()
	local moment = ClockServerService:GetMoment()
	local season: SeasonSharedService.Season = SeasonSharedService:GetSeason()
	for _, farm in FarmServerService:GetFarms() do
		local house = HomeServerService:GetHouse(farm.Id)
		if house then
			local note = SleepRules.note(moment, season, HouseRules.isBurning(house))
			for bed in FarmLayout.Beds do
				UseServerService:SetText(useId(farm.Id, bed), SLEEP, note)
			end
		end
	end
end

local function update(seconds: number)
	showNotes()
	if isNightPassing then
		return
	elseif not SleepRules.isBedtime(ClockServerService:GetMoment()) then
		-- The morning came by itself, while somebody was still awake.
		calm = 0
		for player, sleeper in sleepers :: { [Player]: Sleeper } do
			forget(player)
			task.spawn(getUpAsync, player, sleeper)
		end
		return
	end
	calm = if countSleepers() then calm + seconds else 0
	if calm > LIE then
		calm = 0
		task.spawn(passNightAsync)
	end
end

function Module:Init()
	FarmServerService.Ready:Connect(open)
	FarmServerService.Gone:Connect(close)
	SchedulerSharedService:Every("Sleep", 1, update)
end

return Module
