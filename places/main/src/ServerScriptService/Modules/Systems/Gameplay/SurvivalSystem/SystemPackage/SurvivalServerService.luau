--!strict

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const LiveConfigServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveConfigServerService"
)
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const SurvivalSharedService = require("./SurvivalSharedService")
const SurvivalTypes = require("./SurvivalTypes")

type Contents = SurvivalTypes.Contents

--[[
	How warm the air is at a player, in °C, for one that is in this place, and
	nil for one that isn't. body is where they are.
]]
export type Shelter = (player: Player, body: Vector3) -> number?

--[[
	Every player's warmth and hunger. Once a second it asks where they are and moves
	their bars by the rules of Shared/Sim/Needs. A house, a barn or a car says how warm
	it is there:

		SurvivalServerService:AddShelter(function(player, body)
			return if isInside(body) then 22 else nil
		end)

	A player who is in no shelter is outdoors.
]]
local Module = {}

-- A player's bar is empty. They stay out until WakeUp.
Module.Fainted = Signal.new() :: Signal.Signal<Player, Needs.Need>
-- A player got hungrier or ate, and it does something else to them now.
Module.HungerStageChanged = Signal.new() :: Signal.Signal<Player, Needs.HungerStage>

type Person = {
	Bars: Needs.Bars,
	HungerStage: Needs.HungerStage,
	IsOut: boolean,
	-- How slow the bars make them now
	Speed: number,
	CanSprint: boolean,
	-- What food and drink still do for them: the seconds left, by a Needs.Buff.
	-- It isn't in the save.
	Buffs: { [string]: number },
	-- What their device knows, so that only news goes out
	Sent: { [string]: number },
}

const STARTER_CLOTHES = 8
-- How fast a sleeper gets hungry
const ASLEEP_HUNGER = 0.5
-- What no bar falls below in their sleep. The blanket keeps them just warm enough to get
-- up without frost on the screen.
const LEAST_ASLEEP = { Warmth = 50, Hunger = 20 }
-- The reason of the slow-down
const NEEDS = "Needs"
-- Who says that a player is down
const WHO = "Survival"

local drawer: SaveTypes.Drawer<Contents>? = nil
local shelters: { Shelter } = {}
local people: { [Player]: Person? } = {}

local function contentsOf(player: Player): Contents?
	assert(drawer, "[Survival] SurvivalServerService:Use comes first")
	return SaveServerService:PlayerDrawer(player, drawer)
end

local function isRookie(contents: Contents): boolean
	return contents.played < SurvivalSharedService.RookieSeconds
end

local function send(player: Player, person: Person, name: string, value: number)
	if person.Sent[name] ~= value then
		person.Sent[name] = value
		NetServerService:Send("Delta", player, name, value)
	end
end

-- Shows everybody how cold the player is, and makes them as slow as that.
local function showStage(player: Player, person: Person, bars: Needs.Bars)
	player:SetAttribute(SurvivalSharedService.StageAttribute, Needs.warmthStage(bars))
	local effects = Needs.effects(bars)
	if effects.Speed == person.Speed and effects.CanSprint == person.CanSprint then
		return
	end
	person.Speed, person.CanSprint = effects.Speed, effects.CanSprint
	UseServerService:SlowDown(
		player,
		NEEDS,
		if effects.Speed < 1 or not effects.CanSprint
			then { Factor = effects.Speed, NoRun = not effects.CanSprint }
			else nil
	)
end

-- Takes new bars into use: in the save, on the player's screen and in how fast
-- they walk.
local function setBars(player: Player, person: Person, contents: Contents, bars: Needs.Bars)
	person.Bars = bars
	contents.warmth, contents.hunger = bars.Warmth, bars.Hunger
	player:SetAttribute(SurvivalSharedService.RookieAttribute, isRookie(contents))
	-- An empty bar is 0 and nothing else, so 0.4% still shows as 1.
	send(player, person, SurvivalSharedService.WarmthMessage, math.ceil(bars.Warmth))
	send(player, person, SurvivalSharedService.HungerMessage, math.ceil(bars.Hunger))
	showStage(player, person, bars)
	const hungerStage: Needs.HungerStage = Needs.hungerStage(bars)
	if hungerStage ~= person.HungerStage then
		person.HungerStage = hungerStage
		Module.HungerStageChanged:Fire(player, hungerStage)
	end
end

local function exposureOf(player: Player, body: Vector3): number
	for _, shelter in shelters do
		local air = shelter(player, body)
		if air then
			return air
		end
	end
	-- There is no wind until the weather comes.
	return Needs.outdoors(ClockSharedService:GetAir(), 0)
end

-- The buffs a player has now, which then have so many seconds less.
local function useBuffs(person: Person, seconds: number): { Needs.Buff }
	local list: { Needs.Buff } = {}
	for name, left in person.Buffs do
		table.insert(list, name :: Needs.Buff)
		if left > seconds then
			person.Buffs[name] = left - seconds
		else
			person.Buffs[name] = nil
		end
	end
	return list
end

-- What a player meets for so many seconds in air of this warmth.
local function situationIn(
	air: number,
	person: Person,
	contents: Contents,
	seconds: number
): Needs.Situation
	return {
		Exposure = air,
		ClothingWarmth = STARTER_CLOTHES,
		IsRookie = isRookie(contents),
		Buffs = useBuffs(person, seconds),
		ColdPercent = LiveConfigServerService:GetNumber("ColdPercent"),
		HungerPercent = LiveConfigServerService:GetNumber("HungerPercent"),
	}
end

local function step(player: Player, person: Person, contents: Contents, seconds: number)
	local body = player.Character and player.Character.PrimaryPart
	if body == nil or person.IsOut then
		return
	end
	local situation = situationIn(exposureOf(player, body.Position), person, contents, seconds)
	local change = Needs.warmthChange(person.Bars, situation)
	local bars = Needs.step(person.Bars, situation, seconds)
	contents.played += seconds
	setBars(player, person, contents, bars)
	send(player, person, SurvivalSharedService.ChangeMessage, math.round(change))

	local empty: Needs.Need? = Needs.emptyBar(bars)
	if empty then
		person.IsOut = true
		-- Their device stops their keys too, but only the server can be sure.
		UseServerService:SetState(player, WHO, "Down")
		send(
			player,
			person,
			SurvivalSharedService.FaintMessage,
			SurvivalSharedService.FaintCodes[empty]
		)
		Module.Fainted:Fire(player, empty)
	end
end

--[[
	Sets which drawer of a player's save holds the bars, and gives it to the
	save system.
]]
function Module:Use(newDrawer: SaveTypes.Drawer<Contents>)
	SaveServerService:AddDrawer(newDrawer)
	drawer = newDrawer
end

--[[
	Adds a shelter: a place with an air of its own. The first one that a player is in
	counts, so two of them should not overlap.
]]
function Module:AddShelter(shelter: Shelter)
	table.insert(shelters, shelter)
end

--[[
	A player's bars, or nil while their save isn't open.
]]
function Module:GetBars(player: Player): Needs.Bars?
	local person = people[player]
	return if person then person.Bars else nil
end

--[[
	Warms or feeds a player, such as with a hot drink. Below 0 takes away. With a
	buff it also helps against the cold for so many seconds. The same buff again
	doesn't add up: the longer one counts.
]]
function Module:Give(
	player: Player,
	gains: { Warmth: number?, Hunger: number? },
	buff: Needs.Buff?,
	seconds: number?
)
	local person, contents = people[player], contentsOf(player)
	if person and contents and not person.IsOut then
		if buff and seconds then
			person.Buffs[buff] = math.max(person.Buffs[buff] or 0, seconds)
		end
		setBars(player, person, contents, Needs.add(person.Bars, gains))
	end
end

--[[
	Ends a player's fainting: their bars are half full again. Whoever listens to
	Fainted calls it, once the player is in a warm place.
]]
function Module:WakeUp(player: Player)
	local person, contents = people[player], contentsOf(player)
	if person and contents and person.IsOut then
		person.IsOut = false
		UseServerService:SetState(player, WHO, nil)
		setBars(player, person, contents, Needs.afterFainting(person.Bars))
		send(player, person, SurvivalSharedService.FaintMessage, SurvivalSharedService.Awake)
	end
end

--[[
	Moves a player's bars at once through a time that they slept. airs is how warm it was
	around them, in °C, second by second. Nobody faints in their sleep: warmth stops at 50
	and hunger at 20, and a bar that was lower before stays as it was.
]]
function Module:Sleep(player: Player, airs: { number })
	local person, contents = people[player], contentsOf(player)
	if person == nil or contents == nil or person.IsOut then
		return
	end
	local bars = person.Bars
	local leastWarmth = math.min(bars.Warmth, LEAST_ASLEEP.Warmth)
	local leastHunger = math.min(bars.Hunger, LEAST_ASLEEP.Hunger)
	for _, air in airs do
		local situation = situationIn(air, person, contents, 1)
		situation.HungerPercent = (situation.HungerPercent or 100) * ASLEEP_HUNGER
		bars = Needs.step(bars, situation, 1)
		bars.Warmth = math.max(bars.Warmth, leastWarmth)
		bars.Hunger = math.max(bars.Hunger, leastHunger)
	end
	setBars(player, person, contents, bars)
end

--[[
	Sets how many seconds a player has played in all, for the test panel. It makes
	them new again, or no longer new.
]]
function Module:SetPlayed(player: Player, seconds: number)
	local person, contents = people[player], contentsOf(player)
	if person and contents then
		contents.played = seconds
		setBars(player, person, contents, person.Bars)
	end
end

--[[
	Moves everybody's bars by so many seconds.
]]
function Module:Update(seconds: number)
	for player, person in people :: { [Player]: Person } do
		local contents = contentsOf(player)
		if contents then
			step(player, person, contents, seconds)
		else
			-- They left, and their save is closed.
			people[player] = nil
		end
	end
end

function Module:Init()
	SaveServerService.FarmOpened:Connect(function(_farmId: string, player: Player)
		local contents = contentsOf(player)
		if contents == nil then
			return
		end
		local bars = Needs.forNewPlayer()
		if contents.played > 0 then
			bars.Warmth, bars.Hunger = contents.warmth, contents.hunger
			bars = Needs.afterBreak(bars)
		end
		local person: Person = {
			Bars = bars,
			HungerStage = Needs.hungerStage(bars),
			IsOut = false,
			Speed = 1,
			CanSprint = true,
			Buffs = {},
			Sent = {},
		}
		people[player] = person
		setBars(player, person, contents, bars)
	end)
	SchedulerSharedService:Every("Survival", 1, function(dt: number)
		Module:Update(dt)
	end)
end

return Module
