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

type Person = {
	Round: LettersRules.Round?,
	-- The moment on this server's clock when the letters are back. The save has
	-- the same in real time, for another server. This one also counts when the
	-- clock jumps ahead.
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

local function send(player: Player, round: LettersRules.Round?, now: number)
	NetServerService:Send(
		"Delta",
		player,
		JobSharedService.LettersMessage,
		if round then round.Left else nil,
		if round then LettersRules.secondsToPay(round, now) else nil
	)
end

local function areBack(person: Person, memory: LettersRules.Memory?, now: number): boolean
	local morning = person.Morning
	return LettersRules.areBack(memory, now)
		or (morning ~= nil and ClockSharedService:GetMoment() >= morning)
end

-- Pays a player whose letters are all posted, once the shortest time is over.
local function settle(player: Player, person: Person, now: number)
	local round, memories = person.Round, memoriesOf(player)
	if round == nil or memories == nil or LettersRules.secondsToPay(round, now) ~= 0 then
		return
	end
	local id, pay = JobSharedService.Letters, LettersRules.Pay
	local moment = ClockSharedService:GetMoment()
	local morning = ClockRules.nextTime(moment, MORNING)
	local untilMorning = ClockRules.secondsBetween(moment, morning)
	person.Round = nil
	person.Morning = morning
	memories[id] = LettersRules.paid(memories[id], now, untilMorning)
	EconomyServerService:Earn(player, pay)
	send(player, nil, now)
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
	Whether a player was ever paid for a job. It is false while their save isn't
	open.
]]
function Module:HasDone(player: Player, jobId: string): boolean
	local memories = memoriesOf(player)
	return memories ~= nil and memories[jobId] ~= nil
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
	Gives a player the letters from the board, or tells them why not.
]]
function Module:TakeLetters(player: Player, now: number)
	local memories = memoriesOf(player)
	if memories == nil then
		return
	end
	local person = personOf(player)
	local round = person.Round
	if round then
		local count = #round.Left
		HudServerService:Refuse(
			player,
			if count == 0
				then "Your pay comes in a moment"
				elseif count == 1 then "You still have a letter to post"
				else `You still have {count} letters to post`
		)
	elseif not areBack(person, memories[JobSharedService.Letters], now) then
		HudServerService:Refuse(player, "No more letters today. New ones come at 07:00")
	else
		local new = LettersRules.take(now)
		person.Round = new
		send(player, new, now)
	end
end

--[[
	Posts a player's letter for a house, if they have one and really stand at its
	mailbox.
]]
function Module:Post(player: Player, house: number, now: number)
	local person, position = people[player], mailboxes[house]
	local round = person and person.Round
	if person == nil or round == nil or position == nil then
		return
	end
	local canUse = StateRules.allows(UseServerService:GetState(player), true)
	if
		canUse
		and PlayerBody.reaches(player, position, JobSharedService.Reach + SLACK)
		and LettersRules.post(round, house)
	then
		send(player, round, now)
		settle(player, person, now)
	end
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
]]
function Module:RemovePlayer(player: Player)
	people[player] = nil
end

return Module
