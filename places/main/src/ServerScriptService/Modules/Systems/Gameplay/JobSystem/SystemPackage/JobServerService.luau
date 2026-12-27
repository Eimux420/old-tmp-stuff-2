--!strict

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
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

const JobSharedService = require("./JobSharedService")
const LettersRules = require("./LettersRules")

-- By the job's id
export type Memories = { [string]: LettersRules.Memory }

--[[
	The jobs of each player. The server alone knows which letters they still
	have, checks that they stand at the mailbox, and pays. Every now is a Unix
	time in seconds.
]]
local Module = {}

-- With the player, the job's id and the pay, once a job is paid
Module.Paid = Signal.new() :: Signal.Signal<Player, string, number>

-- The hour at which the board has new letters
const MORNING = 7
-- Studs that a player can have moved since their device asked
const SLACK = 3
-- Hours on the clock. A moment that is counted from the save changes by less than that
-- from one second to the next, because the save has whole seconds.
const SAME_MOMENT = 0.1

type Person = {
	Round: LettersRules.Round?,
	-- The moment on this server's clock when the letters are back. The save has
	-- the same in real time, for another server. This one also counts when the
	-- clock jumps ahead.
	Morning: number?,
	-- The moment on the clock when the board has letters again, once it has none
	NextWork: number?,
	-- What their device knows of that
	Told: string?,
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

local function areBack(person: Person, memory: LettersRules.Memory?, now: number): boolean
	local morning = person.Morning
	return LettersRules.areBack(memory, now)
		or (morning ~= nil and ClockSharedService:GetMoment() >= morning)
end

-- The moment on the clock when the board has new letters. On another server than
-- the one that paid them it can be another hour than the morning.
local function whenBack(person: Person, memory: LettersRules.Memory?, now: number): number
	local wait = if memory then memory.back - now else 0
	return person.Morning or ClockRules.after(ClockSharedService:GetMoment(), wait)
end

-- What the clock shows at a moment, such as "07:00"
local function hourAt(moment: number): string
	local reading = ClockRules.read(moment)
	return string.format("%02d:%02d", reading.Hour, reading.Minute)
end

-- Pays a player whose letters are all posted, once the shortest time is over.
local function settle(player: Player, person: Person, now: number)
	local id, pay = JobSharedService.Letters, LettersRules.Pay
	local memories = memoriesOf(player)
	local memory = memories and memories[id]
	if memories == nil or memory == nil or LettersRules.secondsToPay(memory, now) ~= 0 then
		return
	end
	local moment = ClockSharedService:GetMoment()
	local morning = ClockRules.nextTime(moment, MORNING)
	local untilMorning = ClockRules.secondsBetween(moment, morning)
	person.Morning = morning
	memories[id] = LettersRules.paid(memory, now, untilMorning)
	EconomyServerService:Earn(player, pay)
	send(player)
	Module.Paid:Fire(player, id, pay)
end

-- Tells a player's device when the board has letters again, if it doesn't know that yet.
local function tellBoard(player: Player, person: Person, now: number)
	local hour = Module:GetNextWork(player, now)
	if hour ~= person.Told then
		person.Told = hour
		NetServerService:Send("Delta", player, JobSharedService.BoardMessage, hour)
	end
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
	return areBack(person, memory, now)
end

--[[
	What the clock shows when the board has letters for a player again, such as "07:00". It
	is nil while it has some, while they carry them, and while they wait for the pay.
]]
function Module:GetNextWork(player: Player, now: number): string?
	local memories = memoriesOf(player)
	if memories == nil then
		return nil
	end
	local person, memory = personOf(player), memories[JobSharedService.Letters]
	if person.Round or (memory and memory.due) or areBack(person, memory, now) then
		person.NextWork = nil
		return nil
	end
	local moment, known = whenBack(person, memory, now), person.NextWork
	-- Otherwise it would be another minute every second.
	if known and math.abs(moment - known) < SAME_MOMENT then
		moment = known
	end
	person.NextWork = moment
	return hourAt(moment)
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
	elseif not areBack(person, memory, now) then
		local hour = hourAt(whenBack(person, memory, now))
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
	local memories, person = memoriesOf(player), personOf(player)
	local seconds = LettersRules.secondsToPay(memories and memories[JobSharedService.Letters], now)
	if seconds then
		send(player, {}, seconds)
		settle(player, person, now)
	end
	tellBoard(player, person, now)
end

--[[
	Puts the letters back on the board for a player, as on a new morning. It is
	for the test panel.
]]
function Module:BringBack(player: Player)
	local memories = memoriesOf(player)
	local memory = memories and memories[JobSharedService.Letters]
	if memory then
		memory.back = 0
	end
end

--[[
	Pays those who had to wait for it, and tells the devices when the board has letters.
]]
function Module:Update(now: number)
	for player, person in people do
		if person then
			settle(player, person, now)
			tellBoard(player, person, now)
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
