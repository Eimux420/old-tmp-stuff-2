--!strict

const EconomyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
)
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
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
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const JobDays = require("./JobDays")
const JobSharedService = require("./JobSharedService")
const LettersRules = require("./LettersRules")

-- By the job's id
export type Memories = { [string]: LettersRules.Memory }

--[[
	The jobs of each player, and the letters. The server alone knows which letters
	they still have, checks that they stand at the mailbox, and pays. The logs have a
	service of their own, LogsServerService. Every now is a Unix time in seconds.
]]
local Module = {}

-- With the player, the job's id and the pay, whenever somebody is paid. That is once for
-- all the letters, and once for each log.
Module.Paid = Signal.new() :: Signal.Signal<Player, string, number>

-- Studs that a player can have moved since their device asked
const SLACK = 3

type Person = {
	Round: LettersRules.Round?,
	-- The moment on this server's clock when the letters are back (JobDays)
	Morning: number?,
}

const people: { [Player]: Person? } = {}
const mailboxes: { [number]: Vector3? } = {}
local drawer: SaveTypes.Drawer<Memories>? = nil

local function memoriesOf(player: Player): Memories?
	assert(drawer, "[Jobs] JobServerService:Use comes first")
	return SaveServerService:PlayerDrawer(player, drawer)
end

local function personOf(player: Player): Person
	local person: Person = people[player] or {}
	people[player] = person
	return person
end

local function send(player: Player, left: { number }?, seconds: number?)
	NetServerService:Send("Delta", player, JobSharedService.LettersMessage, left, seconds)
end

-- Pays a player whose letters are all posted, once the shortest time is over.
local function settle(player: Player, person: Person, now: number)
	local id, pay = JobSharedService.Letters, LettersRules.Pay
	local memories = memoriesOf(player)
	local memory = memories and memories[id]
	if memories == nil or memory == nil or LettersRules.secondsToPay(memory, now) ~= 0 then
		return
	end
	local morning, untilMorning = JobDays.nextMorning()
	person.Morning = morning
	memories[id] = LettersRules.paid(memory, now, untilMorning)
	EconomyServerService:Earn(player, pay)
	send(player)
	Module.Paid:Fire(player, id, pay)
end

--[[
	Sets which drawer of a player's save remembers their jobs, and gives it to
	the save system.
]]
function Module:Use(newDrawer: SaveTypes.Drawer<Memories>)
	SaveServerService:AddDrawer(newDrawer)
	drawer = newDrawer
end

--[[
	Says where the mailbox of a house is.
]]
function Module:AddMailbox(house: number, position: Vector3)
	mailboxes[house] = position
end

--[[
	What a player's save remembers of their jobs, by the job's id, or nil while it isn't
	open. It is the save itself, so what somebody changes in it is kept.
]]
function Module:GetMemories(player: Player): Memories?
	return memoriesOf(player)
end

--[[
	Whether a player was ever paid for a job. It is false while their save isn't
	open.
]]
function Module:HasDone(player: Player, jobId: string): boolean
	local memories = memoriesOf(player)
	local memory = memories and memories[jobId]
	return memory ~= nil and memory.n > 0
end

--[[
	Whether the board has the letters for a player now. It has none while they carry
	them or wait for the pay, and after that until the next morning.
]]
function Module:AreOnBoard(player: Player, now: number): boolean
	local memories = memoriesOf(player)
	if memories == nil then
		return false
	end
	local person, memory = personOf(player), memories[JobSharedService.Letters]
	if person.Round or (memory and memory.due) then
		return false
	end
	return JobDays.areBack(memory, person.Morning, now)
end

--[[
	The moment on the clock when the board has the letters for a player again.
]]
function Module:WhenBack(player: Player, now: number): number
	local memories = memoriesOf(player)
	local memory = memories and memories[JobSharedService.Letters]
	return JobDays.whenBack(memory, personOf(player).Morning, now)
end

--[[
	The numbers of the houses that still wait for a letter from this player, or
	nil when they have no letters.
]]
function Module:GetLetters(player: Player): { number }?
	local person = people[player]
	local round = person and person.Round
	return if round then table.clone(round.Left) else nil
end

--[[
	Whether a player has posted all their letters and still waits for the pay.
]]
function Module:IsPayDue(player: Player): boolean
	local memories = memoriesOf(player)
	local memory = memories and memories[JobSharedService.Letters]
	return memory ~= nil and memory.due ~= nil
end

--[[
	Gives a player the letters from the board, or tells them why not.
]]
function Module:TakeLetters(player: Player, now: number)
	local memories = memoriesOf(player)
	if memories == nil then
		HudServerService:Refuse(player, "One moment, please.")
		return
	end
	local person, memory = personOf(player), memories[JobSharedService.Letters]
	local round = person.Round
	if round then
		local count = #round.Left
		HudServerService:Refuse(
			player,
			if count == 1
				then "You still have a letter to post"
				else `You still have {count} letters to post`
		)
	elseif memory and memory.due then
		HudServerService:Refuse(player, "Your pay comes in a moment")
	elseif not JobDays.areBack(memory, person.Morning, now) then
		local hour = JobDays.hourAt(Module:WhenBack(player, now))
		HudServerService:Refuse(player, `No more letters today. New ones come at {hour}`)
	else
		local new = LettersRules.take(now)
		person.Round = new
		send(player, new.Left)
	end
end

--[[
	Posts a player's letter for a house, if they have one and really stand at its
	mailbox.
]]
function Module:Post(player: Player, house: number, now: number)
	local person, position, memories = people[player], mailboxes[house], memoriesOf(player)
	local round = person and person.Round
	if person == nil or round == nil or position == nil or memories == nil then
		return
	end
	local canPost = StateRules.allows(UseServerService:GetState(player), true)
		and PlayerBody.reaches(player, position, JobSharedService.Reach + SLACK)
	if not (canPost and LettersRules.post(round, house)) then
		return
	end
	if #round.Left > 0 then
		send(player, round.Left)
		return
	end
	local id = JobSharedService.Letters
	local memory = LettersRules.finish(memories[id], round)
	person.Round = nil
	memories[id] = memory
	send(player, {}, LettersRules.secondsToPay(memory, now))
	settle(player, person, now)
end

--[[
	Starts with a player whose save is open. Pay that they had to wait for when
	they left comes now.
]]
function Module:AddPlayer(player: Player, now: number)
	local memories = memoriesOf(player)
	local seconds = LettersRules.secondsToPay(memories and memories[JobSharedService.Letters], now)
	if seconds then
		send(player, {}, seconds)
		settle(player, personOf(player), now)
	end
end

--[[
	Puts the letters and the logs back on the board for a player, as on a new morning.
	It is for the test panel.
]]
function Module:BringBack(player: Player)
	local memories = memoriesOf(player)
	for _, id in { JobSharedService.Letters, JobSharedService.Logs } do
		local memory = memories and memories[id]
		if memory then
			memory.back = 0
		end
	end
end

--[[
	Pays a player for the letters as if they had posted them all. It is for the test panel.
]]
function Module:FinishLetters(player: Player, now: number)
	local memories = memoriesOf(player)
	if memories == nil then
		return
	end
	local person, id = personOf(player), JobSharedService.Letters
	local round: LettersRules.Round = { TakenAt = now - LettersRules.MinSeconds, Left = {} }
	person.Round = nil
	memories[id] = LettersRules.finish(memories[id], round)
	settle(player, person, now)
end

--[[
	Pays those who had to wait for it.
]]
function Module:Update(now: number)
	for player, person in people do
		if person then
			settle(player, person, now)
		end
	end
end

--[[
	Forgets a player who left. The letters they still had are on the board again.
	Pay that was on its way waits in their save.
]]
function Module:RemovePlayer(player: Player)
	people[player] = nil
end

return Module
