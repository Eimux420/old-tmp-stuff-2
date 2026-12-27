--!strict

const EconomyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const PlayerBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

const JobDays = require("./JobDays")
const JobServerService = require("./JobServerService")
const JobSharedService = require("./JobSharedService")
const LettersRules = require("./LettersRules")
const LogsRules = require("./LogsRules")

--[[
	The logs for Mirja's shop (docs/specs/firewood-job.md): who has the job, which logs
	they fetched, and the pay for each one.

	A log is a thing that ItemServerService carries and loads as any other. It is in no
	farm's list, so no save ever has one, and it has to go when its player or its farm
	does. Whoever calls TakeJob, Fetch or Bring has checked that the player stands at the
	board, the woodpile or the rack. Every now is a Unix time in seconds.
]]
local Module = {}

-- The type of a log among the things
const LOG = "log"
const NEWS, NEWS_SECONDS = "Logs", 6

type Person = {
	Round: LogsRules.Round?,
	-- The moment on this server's clock when the board has new logs (JobDays)
	Morning: number?,
	-- What their device knows, by the message, so that it hears only what is new
	Told: { [string]: string? },
}

-- A log on its way from the woodpile to the rack
type Log = { Uid: string, Fetcher: Player }

const people: { [Player]: Person? } = {}
const logs: { Log } = {}
local buildLog: (() -> Model)? = nil

local function personOf(player: Player): Person
	local current = people[player]
	if current then
		return current
	end
	local new: Person = { Round = nil, Morning = nil, Told = {} }
	people[player] = new
	return new
end

local function roundOf(player: Player): LogsRules.Round?
	local person = people[player]
	return if person then person.Round else nil
end

local function memoryOf(player: Player): LettersRules.Memory?
	local memories = JobServerService:GetMemories(player)
	return if memories then memories[JobSharedService.Logs] else nil
end

local function areBack(player: Player, now: number): boolean
	return JobDays.areBack(memoryOf(player), personOf(player).Morning, now)
end

local function tellNews(player: Player, words: string)
	HudServerService:Warn(player, NEWS, "News", words, NEWS_SECONDS)
end

-- Takes a log out of the world for good, out of hands and off a van too.
local function takeAway(uid: string)
	for index, log in logs do
		if log.Uid == uid then
			table.remove(logs, index)
			break
		end
	end
	ItemServerService:Remove(uid)
end

local function takeAllAway(isMeant: (log: Log) -> boolean)
	for _, log in table.clone(logs) do
		if isMeant(log) then
			takeAway(log.Uid)
		end
	end
end

local function idInHands(player: Player): string?
	local item = ItemServerService:GetCarried(player)
	return if item and item.Record.t == LOG then item.Record.u else nil
end

-- Whether it is in somebody's hands or on a van
local function isLoaded(uid: string): boolean
	local record = ItemServerService:Read(uid)
	return record ~= nil and record.at ~= ItemSharedService.InWorld
end

-- How many logs are on their way to the rack for a player: those they fetched, and one
-- of a friend's in their hands
local function countLoaded(player: Player): number
	local inHands = idInHands(player)
	local count = 0
	for _, log in logs do
		if log.Uid == inHands or (log.Fetcher == player and isLoaded(log.Uid)) then
			count += 1
		end
	end
	return count
end

-- Tells a device something, unless it knows that already.
local function tellNew(player: Player, message: string, first: any, second: any, third: any)
	local told, words = personOf(player).Told, `{first} {second} {third}`
	if told[message] ~= words then
		told[message] = words
		NetServerService:Send("Delta", player, message, first, second, third)
	end
end

local function tell(player: Player, now: number)
	local round = roundOf(player)
	tellNew(
		player,
		JobSharedService.LogsMessage,
		if round then round.Brought else nil,
		countLoaded(player),
		idInHands(player) ~= nil
	)
	tellNew(
		player,
		JobSharedService.BoardMessage,
		JobServerService:AreOnBoard(player, now),
		Module:AreOnBoard(player, now),
		nil
	)
end

-- The one of a player's own logs that lies around farthest from them, or nil when all
-- are in hands or on vans
local function farthestLoose(player: Player, from: Vector3): string?
	local farthest: string? = nil
	local most = -1
	for _, log in logs do
		local at = if log.Fetcher == player and not isLoaded(log.Uid)
			then ItemServerService:Find(log.Uid)
			else nil
		local distance = if at then (at.Position - from).Magnitude else -1
		if distance > most then
			farthest, most = log.Uid, distance
		end
	end
	return farthest
end

local function countFetched(player: Player): number
	local count = 0
	for _, log in logs do
		if log.Fetcher == player then
			count += 1
		end
	end
	return count
end

--[[
	Sets who makes the model of a log. It needs what ItemServerService asks of a model.
]]
function Module:SetModel(build: () -> Model)
	buildLog = build
end

--[[
	How many logs a player has brought in the job they do now, or nil without the job.
]]
function Module:GetBrought(player: Player): number?
	local round = roundOf(player)
	return if round then round.Brought else nil
end

--[[
	Whether the board has the logs for a player now. They come after the first letters.
]]
function Module:AreOnBoard(player: Player, now: number): boolean
	if roundOf(player) or not JobServerService:HasDone(player, JobSharedService.Letters) then
		return false
	end
	return LogsRules.brought(memoryOf(player), areBack(player, now)) < LogsRules.Count
end

--[[
	Gives a player the job from the board, or tells them why not. Who left in the middle
	of it goes on where they were.
]]
function Module:TakeJob(player: Player, now: number)
	if JobServerService:GetMemories(player) == nil then
		HudServerService:Refuse(player, "One moment, please.")
		return
	end
	local round = roundOf(player)
	if round then
		local count = LogsRules.Count - round.Brought
		HudServerService:Refuse(
			player,
			if count == 1
				then "You still have a log to bring"
				else `You still have {count} logs to bring`
		)
	elseif not JobServerService:HasDone(player, JobSharedService.Letters) then
		HudServerService:Refuse(player, "Post Mirja's letters first")
	elseif not Module:AreOnBoard(player, now) then
		local hour = JobDays.hourWhenBack(memoryOf(player), personOf(player).Morning, now)
		HudServerService:Refuse(player, `No more logs today. New ones come at {hour}`)
	else
		local brought = LogsRules.brought(memoryOf(player), areBack(player, now))
		local count = LogsRules.Count - brought
		personOf(player).Round = { Brought = brought }
		tell(player, now)
		tellNews(
			player,
			if count == 1
				then "Fetch a log. Follow the yellow mark."
				else `Fetch {count} logs. Follow the yellow mark.`
		)
	end
end

--[[
	Gives a player a log from the woodpile, which is at this place. They never have more of
	them than they still have to bring: the one that lies farthest away goes then.
]]
function Module:Fetch(player: Player, at: CFrame, now: number)
	local round, body = roundOf(player), PlayerBody.standing(player)
	if round == nil or body == nil or ItemServerService:GetCarried(player) then
		return
	end
	if countFetched(player) >= LogsRules.Count - round.Brought then
		local lost = farthestLoose(player, body.Position)
		if lost == nil then
			HudServerService:Refuse(player, "You have all the logs you need")
			return
		end
		takeAway(lost)
	end
	assert(buildLog, "[Jobs] LogsServerService:SetModel comes first")
	local model = buildLog()
	-- If it is ever lost, it comes back here.
	model:PivotTo(at)
	local uid = SaveServerService:NewId(FarmServerService:GetKeeperOf(player))
	local item = ItemServerService:Adopt(
		{ u = uid, t = LOG, at = ItemSharedService.InWorld, c = 100 },
		model
	)
	table.insert(logs, { Uid = uid, Fetcher = player })
	ItemServerService:PutInHands(player, item)
	tell(player, now)
end

--[[
	Takes the log in a player's hands for the rack, and pays for it.
]]
function Module:Bring(player: Player, now: number)
	local uid = idInHands(player)
	if uid == nil then
		return
	end
	local round, memories = roundOf(player), JobServerService:GetMemories(player)
	if round == nil or memories == nil then
		HudServerService:Refuse(player, "Take this job at Mirja's board first")
		return
	end
	local id, person = JobSharedService.Logs, personOf(player)
	local memory = memories[id]
	local back = if memory then memory.back else 0
	if areBack(player, now) then
		-- The first log of the day says when the board has new ones.
		local morning, untilMorning = JobDays.nextMorning()
		person.Morning = morning
		back = math.ceil(now + untilMorning)
	end
	takeAway(uid)
	memories[id] = LogsRules.bring(memory, round, back)
	EconomyServerService:Earn(player, LogsRules.Pay)
	if LogsRules.isDone(round) then
		person.Round = nil
		takeAllAway(function(log: Log): boolean
			return log.Fetcher == player
		end)
		local hour = JobDays.hourWhenBack(memories[id], person.Morning, now)
		tellNews(player, `All {LogsRules.Count} logs. New work comes at {hour}.`)
	end
	tell(player, now)
	JobServerService.Paid:Fire(player, id, LogsRules.Pay)
end

--[[
	Tells the devices what they don't know yet: a log can also move without a word here,
	and the board has new work in the morning.
]]
function Module:Update(now: number)
	for player in people do
		tell(player, now)
	end
end

--[[
	Tells it at once when a log was picked up, put down or loaded. player did it, or nobody.
]]
function Module:SeeMoved(uid: string, player: Player?, now: number)
	for _, log in logs do
		if log.Uid == uid then
			tell(log.Fetcher, now)
			if player and player ~= log.Fetcher then
				tell(player, now)
			end
			return
		end
	end
end

--[[
	Starts with a player whose save is open.
]]
function Module:AddPlayer(player: Player, now: number)
	personOf(player)
	tell(player, now)
end

--[[
	Takes the logs of a farm out of the world when it closes.
]]
function Module:CloseFarm(farmId: string)
	takeAllAway(function(log: Log): boolean
		return ThingId.farmOf(log.Uid) == farmId
	end)
end

--[[
	Forgets a player who left, and takes their logs out of the world. How many they
	brought today is in their save.
]]
function Module:RemovePlayer(player: Player)
	people[player] = nil
	takeAllAway(function(log: Log): boolean
		return log.Fetcher == player
	end)
end

return Module
