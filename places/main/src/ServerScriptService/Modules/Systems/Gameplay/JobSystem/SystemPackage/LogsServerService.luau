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
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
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
	are for them, and the pay for each one.

	A log is a thing that ItemServerService carries and loads as any other. It is in no
	farm's list, so no save ever has one, and it has to go when its player or its farm
	does. Whoever calls TakeJob, Fetch or Bring has checked that the player stands at the
	board, the woodpile or the rack. Every now is a Unix time in seconds.
]]
local Module = {}

-- The type of a log among the things
const LOG = "log"
const NEWS, NEWS_SECONDS = "Logs", 6
-- Studs to the van of a friend that somebody loads or rides in
const BESIDE = 150
-- How many logs of one player others can have, so that nobody fills the map with them
const MOST_WITH_OTHERS = LogsRules.Count

-- Hours on the clock. A moment that is counted from the save changes by less than that
-- from one second to the next, because the save has whole seconds.
const SAME_MOMENT = 0.1

type Person = {
	Round: LogsRules.Round?,
	-- The moment on this server's clock when the board has new logs (JobDays)
	Morning: number?,
	-- The moment on the clock when they find work again, once there is none
	NextWork: number?,
	-- What their device knows, by the message, so that it hears only what is new
	Told: { [string]: string? },
}

-- A log between the woodpile and the rack
type Log = {
	Uid: string,
	-- Who fetched it for their job, or got it for one of theirs that a friend brought
	Owner: Player,
}

-- Where a log is for its owner: in their hands or on a van with them, on the ground, or
-- in the hands or on the van of somebody else
type Where = "WithOwner" | "OnGround" | "WithOthers"

const people: { [Player]: Person? } = {}
const logs: { Log } = {}
local buildLog: (() -> Model)? = nil

local function personOf(player: Player): Person
	local current = people[player]
	if current then
		return current
	end
	local new: Person = { Round = nil, Morning = nil, NextWork = nil, Told = {} }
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

local function morningOf(player: Player): number?
	local person = people[player]
	return if person then person.Morning else nil
end

local function areBack(player: Player, now: number): boolean
	return JobDays.areBack(memoryOf(player), morningOf(player), now)
end

-- The moment on the clock when the board has new logs for a player
local function whenBack(player: Player, now: number): number
	return JobDays.whenBack(memoryOf(player), morningOf(player), now)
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

local function logOf(uid: string?): Log?
	for _, log in logs do
		if log.Uid == uid then
			return log
		end
	end
	return nil
end

-- Whether a log on a van is with a player: on the van of the farm they play on, wherever
-- that is, or on another one beside them.
local function isOnVanWith(player: Player, vanId: string, uid: string): boolean
	if ThingId.farmOf(vanId) == FarmServerService:GetKeeperOf(player) then
		return true
	end
	local body, at = PlayerBody.living(player), ItemServerService:Find(uid)
	return body ~= nil and at ~= nil and (at.Position - body.Position).Magnitude <= BESIDE
end

local function whereIs(log: Log): Where
	local record = ItemServerService:Read(log.Uid)
	local place = if record then Places.read(record.at) else nil
	if place == nil or place.Holder == nil then
		return "OnGround"
	end
	local isWithOwner = if place.Kind == "cargo"
		then isOnVanWith(log.Owner, place.Holder, log.Uid)
		else idInHands(log.Owner) == log.Uid
	return if isWithOwner then "WithOwner" else "WithOthers"
end

local function countOwn(player: Player, where: Where): number
	local count = 0
	for _, log in logs do
		if log.Owner == player and whereIs(log) == where then
			count += 1
		end
	end
	return count
end

-- The one of a player's own logs in such a place that is farthest from them, or nil
-- without any there
local function farthestOwn(player: Player, where: Where): Log?
	local body = PlayerBody.living(player)
	local from = if body then body.Position else Vector3.zero
	local farthest: Log? = nil
	local most = -1
	for _, log in logs do
		local at = if log.Owner == player and whereIs(log) == where
			then ItemServerService:Find(log.Uid)
			else nil
		local distance = if at then (at.Position - from).Magnitude else -1
		if distance > most then
			farthest, most = log, distance
		end
	end
	return farthest
end

-- How many logs are on their way to the rack with a player: their own, and one of a
-- friend's in their hands
local function countLoaded(player: Player): number
	local inHands = logOf(idInHands(player))
	local own = countOwn(player, "WithOwner")
	return if inHands and inHands.Owner ~= player then own + 1 else own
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
		Module:GetNextWork(player, now)
	)
end

-- Why the board has no logs for a player
local function whyNone(player: Player, now: number): string
	if JobServerService:GetMemories(player) == nil then
		return "One moment, please."
	elseif not JobServerService:HasDone(player, JobSharedService.Letters) then
		return "Post Mirja's letters first"
	end
	return `No more logs today. New ones come at {JobDays.hourAt(whenBack(player, now))}`
end

-- Whoever brought a friend's log gives them one of their own for it. So both still have
-- as many as they need, whatever log they take off the van.
local function giveBack(player: Player, friend: Player)
	local own = farthestOwn(player, "WithOwner") or farthestOwn(player, "OnGround")
	if own and roundOf(friend) then
		own.Owner = friend
	end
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
	What the clock shows when there is work for a player again, letters or logs, such as
	"07:00". It is nil while they do a job, wait for their pay, or find one on the board.
]]
function Module:GetNextWork(player: Player, now: number): string?
	if JobServerService:GetMemories(player) == nil then
		return nil
	end
	local person = personOf(player)
	if
		person.Round
		or JobServerService:GetLetters(player)
		or JobServerService:IsPayDue(player)
		or JobServerService:AreOnBoard(player, now)
		or Module:AreOnBoard(player, now)
	then
		person.NextWork = nil
		return nil
	end
	local soonest = math.min(JobServerService:WhenBack(player, now), whenBack(player, now))
	local known = person.NextWork
	-- Otherwise the board would say another minute every second.
	local moment = if known and math.abs(soonest - known) < SAME_MOMENT then known else soonest
	person.NextWork = moment
	return JobDays.hourAt(moment)
end

--[[
	Gives a player the job from the board, or tells them why not. Who left in the middle
	of it goes on where they were.
]]
function Module:TakeJob(player: Player, now: number)
	local round = roundOf(player)
	if round then
		local count = LogsRules.Count - round.Brought
		HudServerService:Refuse(
			player,
			if count == 1
				then "You still have a log to bring"
				else `You still have {count} logs to bring`
		)
	elseif not Module:AreOnBoard(player, now) then
		HudServerService:Refuse(player, whyNone(player, now))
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
	them than they still have to bring: the one that lies farthest away goes then. A log
	that somebody else has doesn't count, so nobody can keep a player from their job.
]]
function Module:Fetch(player: Player, at: CFrame, now: number)
	local round = roundOf(player)
	if
		round == nil
		or PlayerBody.standing(player) == nil
		or ItemServerService:GetCarried(player)
	then
		return
	end
	local needed, loaded = LogsRules.Count - round.Brought, countOwn(player, "WithOwner")
	if loaded >= needed then
		HudServerService:Refuse(player, "You have all the logs you need")
		return
	end
	local lost: Log? = nil
	if loaded + countOwn(player, "OnGround") >= needed then
		lost = farthestOwn(player, "OnGround")
	elseif countOwn(player, "WithOthers") >= MOST_WITH_OTHERS then
		lost = farthestOwn(player, "WithOthers")
	end
	if lost then
		takeAway(lost.Uid)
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
	table.insert(logs, { Uid = uid, Owner = player })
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
		HudServerService:Refuse(
			player,
			if Module:AreOnBoard(player, now)
				then "Take this job at Mirja's board first"
				else whyNone(player, now)
		)
		return
	end
	local id, person, log = JobSharedService.Logs, personOf(player), logOf(uid)
	local memory = memories[id]
	local back = if memory then memory.back else 0
	if round.Brought == 0 then
		-- The first log says when the board has new ones. Who is still busy with the
		-- others by then finds the new ones there afterwards.
		local morning, untilMorning = JobDays.nextMorning()
		person.Morning = morning
		back = math.ceil(now + untilMorning)
	end
	takeAway(uid)
	memories[id] = LogsRules.bring(memory, round, back)
	EconomyServerService:Earn(player, LogsRules.Pay)
	if log and log.Owner ~= player then
		giveBack(player, log.Owner)
	end
	if LogsRules.isDone(round) then
		person.Round = nil
		takeAllAway(function(other: Log): boolean
			return other.Owner == player and whereIs(other) ~= "WithOthers"
		end)
		local when = if areBack(player, now)
			then "The board has new ones."
			else `New ones come at {JobDays.hourAt(whenBack(player, now))}.`
		tellNews(player, `All {LogsRules.Count} logs. {when}`)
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
	local log = logOf(uid)
	if log == nil then
		return
	end
	tell(log.Owner, now)
	if player and player ~= log.Owner and people[player] then
		tell(player, now)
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
		return log.Owner == player
	end)
end

return Module
