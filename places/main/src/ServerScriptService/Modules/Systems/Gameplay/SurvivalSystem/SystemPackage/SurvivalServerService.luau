--!strict

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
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
export type Place = (player: Player, body: Vector3) -> number?

--[[
	Every player's warmth. Once a second it asks where they are and moves their
	bar by the rules of Shared/Sim/Needs. A house, a barn or a car says how warm
	it is there:

		SurvivalServerService:AddPlace(function(player, body)
			return if isInside(body) then 22 else nil
		end)

	A player who is in none of the places is outdoors.
]]
local Module = {}

-- A player's bar is empty. They stay out until WakeUp.
Module.Fainted = Signal.new() :: Signal.Signal<Player, Needs.Need>

type Person = {
	Bars: Needs.Bars,
	IsOut: boolean,
	-- What their device knows, so that only news goes out
	Sent: { [string]: number },
}

const STARTER_CLOTHES = 8
const ROOKIE_SECONDS = 45 * 60
-- The reason of the slow-down
const COLD = "Cold"

local drawer: SaveTypes.Drawer<Contents>? = nil
local places: { Place } = {}
local people: { [Player]: Person? } = {}

local function contentsOf(player: Player): Contents?
	assert(drawer, "[Survival] SurvivalServerService:Use comes first")
	return SaveServerService:PlayerDrawer(player, drawer)
end

local function send(player: Player, person: Person, name: string, value: number)
	if person.Sent[name] ~= value then
		person.Sent[name] = value
		NetServerService:Send("Delta", player, name, value)
	end
end

local function showStage(player: Player, bars: Needs.Bars)
	local stage = Needs.warmthStage(bars)
	if player:GetAttribute(SurvivalSharedService.StageAttribute) == stage then
		return
	end
	player:SetAttribute(SurvivalSharedService.StageAttribute, stage)
	local effects = Needs.effects(bars)
	UseServerService:SlowDown(
		player,
		COLD,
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
	-- An empty bar is 0 and nothing else, so 0.4% still shows as 1.
	send(player, person, SurvivalSharedService.WarmthMessage, math.ceil(bars.Warmth))
	showStage(player, bars)
end

local function exposureOf(player: Player, body: Vector3): number
	for _, place in places do
		local air = place(player, body)
		if air then
			return air
		end
	end
	-- There is no wind until the weather comes.
	return Needs.outdoors(ClockSharedService:GetAir(), 0)
end

local function step(player: Player, person: Person, contents: Contents, seconds: number)
	local body = player.Character and player.Character.PrimaryPart
	if body == nil or person.IsOut then
		return
	end
	local situation: Needs.Situation = {
		Exposure = exposureOf(player, body.Position),
		ClothingWarmth = STARTER_CLOTHES,
		IsRookie = contents.played < ROOKIE_SECONDS,
	}
	local change = Needs.warmthChange(person.Bars, situation)
	local bars = Needs.step(person.Bars, situation, seconds)
	-- Nobody gets hungry before hunger-food brings something to eat.
	bars.Hunger = person.Bars.Hunger
	contents.played += seconds
	setBars(player, person, contents, bars)
	send(player, person, SurvivalSharedService.ChangeMessage, math.round(change))

	local empty: Needs.Need? = Needs.emptyBar(bars)
	if empty then
		person.IsOut = true
		send(player, person, SurvivalSharedService.FaintMessage, 1)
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
	Adds a place with an air of its own. The first place that a player is in
	counts, so two of them should not overlap.
]]
function Module:AddPlace(place: Place)
	table.insert(places, place)
end

--[[
	A player's bars, or nil while their save isn't open.
]]
function Module:GetBars(player: Player): Needs.Bars?
	local person = people[player]
	return if person then person.Bars else nil
end

--[[
	Warms or feeds a player, such as with a hot drink. Below 0 takes away.
]]
function Module:Give(player: Player, gains: { Warmth: number?, Hunger: number? })
	local person, contents = people[player], contentsOf(player)
	if person and contents and not person.IsOut then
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
		setBars(player, person, contents, Needs.afterFainting(person.Bars))
		send(player, person, SurvivalSharedService.FaintMessage, 0)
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
		local person: Person = { Bars = bars, IsOut = false, Sent = {} }
		people[player] = person
		setBars(player, person, contents, bars)
	end)
	SchedulerSharedService:Every("Survival", 1, function(dt: number)
		Module:Update(dt)
	end)
end

return Module
