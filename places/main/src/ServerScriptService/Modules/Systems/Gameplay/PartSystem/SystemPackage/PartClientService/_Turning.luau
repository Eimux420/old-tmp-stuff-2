--!strict

const Players = game:GetService("Players")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)

const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./_PartWorld")

--[[
	The player's own hands on the bolts. A turn shows at once, timed by the
	rules the server uses too, and the server's answer wins in the end (file
	04, section 7.3).

	It does not know what presses it. A ring, a trigger, the scroll wheel and
	Tighten all come here alike, and a "tap on, tap off" setting can too (file
	04, section 10.3): one tap presses, the next one lets go.
]]
local Module = {}

export type Bolt = {
	Key: string, -- from PartWorld.boltKey
	CarPart: PartWorld.CarPart,
	CarUid: string,
	SlotId: string,
	Number: number, -- which of the part's bolts, from 1
}

-- Why a bolt does not turn.
export type Refusal =
	"Held" -- by another player
	| "AtEnd" -- it is as tight, or as loose, as it gets
	| "Busy" -- this player's last two turns are not done yet

type Held = {
	Bolt: Bolt,
	Turn: Bolting.Turn,
}

-- A turn that runs for as many steps as the wheel was scrolled.
type Scrolled = {
	Bolt: Bolt,
	Turn: Bolting.Turn,
	Wanted: number,
}

-- Where a bolt came to, until the server says so too.
type Guess = {
	Step: number,
	Until: number,
}

-- How long the client keeps to its own answer, in seconds. The server's
-- comes a message there and back later.
const GUESS_TIME = 1
-- Part of a step before the end of a scrolled turn when the client lets go.
-- Later notches still join in until then, and the server hears it in time.
const SCROLL_LEAD = 0.5

const queue: Bolting.Queue = {}
const guesses: { [string]: Guess? } = {}
local toolId = PartConfig.FirstTool
local held: Held? = nil
local scrolled: Scrolled? = nil
-- The bolts Tighten all looks after, or nil while it is off.
local rest: { Bolt }? = nil
local onStep: ((key: string, step: number) -> ())? = nil

local function isTaken(bolt: Bolt): boolean
	return PartWorld.isTaken(bolt.CarPart, bolt.Number)
end

-- The bolt's step as the server last said, or this player's own last answer
-- while that is newer.
local function restingStep(bolt: Bolt, now: number): number
	local bolts = bolt.CarPart.Model:GetAttribute("Bolts")
	local known = if typeof(bolts) == "string" then bolts else bolt.CarPart.Bolts
	local step = if bolt.Number <= #known then Bolting.stepOf(known, bolt.Number) else 0
	local guess = guesses[bolt.Key]
	if guess == nil then
		return step
	elseif guess.Step == step or now > guess.Until or isTaken(bolt) then
		guesses[bolt.Key] = nil
		return step
	end
	return guess.Step
end

local function isOn(job: Bolting.Job, bolt: Bolt): boolean
	return job.Uid == bolt.CarPart.Uid and job.Bolt == bolt.Number
end

local function send(bolt: Bolt, mode: string)
	NetClientService:Fire("Bolt", bolt.CarUid, bolt.SlotId, bolt.Number, mode)
end

local function start(bolt: Bolt, sign: number): (Bolting.Turn?, Refusal?)
	if isTaken(bolt) then
		return nil, "Held"
	elseif #queue >= Bolting.MostTurns then
		return nil, "Busy"
	end
	local now = os.clock()
	local step = restingStep(bolt, now)
	local tool = PartConfig.ToolById[toolId]
	assert(tool, "UseTool only gets tools from PartConfig")
	local slowness = PartSharedService:SlownessOf(Players.LocalPlayer)
	local seconds = PartConfig.boltSeconds(tool, sign) * slowness
	local turn = Bolting.push(queue, bolt.CarPart.Uid, bolt.Number, step, sign, seconds, now)
	if turn == nil then
		return nil, "AtEnd"
	end
	send(bolt, if sign > 0 then PartSharedService.Tighten else PartSharedService.Loosen)
	return turn, nil
end

-- Ends a turn after this many steps, unless it ends by then anyway.
local function stop(bolt: Bolt, turn: Bolting.Turn, steps: number, now: number)
	if now < Bolting.endsAt(turn) and steps < turn.Steps then
		Bolting.stopAfter(turn, steps, now)
		send(bolt, PartSharedService:StopMode(steps))
	end
end

-- Ends a scrolled turn after the steps that were scrolled. It was started as
-- a whole one, and would go on to its end.
local function stopScrolled(now: number)
	local current = scrolled
	if current then
		scrolled = nil
		stop(current.Bolt, current.Turn, current.Wanted, now)
	end
end

local function finishScrolled(now: number)
	local current = scrolled
	if current and Bolting.progress(current.Turn, now) >= current.Wanted - SCROLL_LEAD then
		stopScrolled(now)
	end
end

-- Gives up the bolt in hand when another player has it: both pressed it at
-- about the same time, and the server took the other one. Gives whether it did.
local function giveUpTaken(): boolean
	local current: (Held | Scrolled)? = held or scrolled
	if current == nil or not isTaken(current.Bolt) then
		return false
	end
	local wasTurning = false
	for index = #queue, 1, -1 do
		if isOn(queue[index], current.Bolt) then
			table.remove(queue, index)
			wasTurning = true
		end
	end
	held = nil
	scrolled = nil
	if wasTurning then
		-- In case the server took both of them, one after the other.
		send(current.Bolt, PartSharedService:StopMode(1))
	end
	return wasTurning
end

-- Takes the next bolt of Tighten all once the last one is done. It comes back
-- to a bolt another player holds.
local function goOn(now: number)
	local bolts = rest
	if bolts == nil or #queue > 0 then
		return
	end
	local isDone = true
	for _, bolt in bolts do
		if restingStep(bolt, now) < Bolting.StepsPerBolt then
			isDone = false
			local turn = start(bolt, 1)
			if turn then
				held = { Bolt = bolt, Turn = turn }
				return
			end
		end
	end
	if isDone then
		rest = nil
		held = nil
	end
end

local function onMoved(job: Bolting.Job, step: number)
	if onStep then
		onStep(PartWorld.boltKey(job.Uid, job.Bolt), step)
	end
end

local function onEnded(job: Bolting.Job)
	guesses[PartWorld.boltKey(job.Uid, job.Bolt)] = {
		Step = Bolting.endStep(job.Turn),
		Until = os.clock() + GUESS_TIME,
	}
end

--[[
	Sets who hears of every step this player turns.
]]
function Module:Listen(heard: (key: string, step: number) -> ())
	onStep = heard
end

function Module:UseTool(newToolId: string)
	toolId = newToolId
end

--[[
	How far a bolt shows, from 0 to 8, parts of a step included.
]]
function Module:LevelOf(bolt: Bolt, now: number): number
	for index = #queue, 1, -1 do
		local job = queue[index]
		if isOn(job, bolt) and (index == 1 or now >= job.Turn.StartsAt) then
			return job.Turn.From + job.Turn.Sign * Bolting.progress(job.Turn, now)
		end
	end
	return restingStep(bolt, now)
end

--[[
	Whether the player's hands are on this bolt right now.
]]
function Module:IsTurning(bolt: Bolt): boolean
	local job = queue[1]
	return job ~= nil and isOn(job, bolt)
end

--[[
	Takes the hands off the bolts. The step that has begun still finishes, and
	so do steps that were scrolled. It stops Tighten all too.
]]
function Module:LetGo()
	rest = nil
	local now = os.clock()
	stopScrolled(now)
	local current = held
	if current then
		held = nil
		stop(current.Bolt, current.Turn, Bolting.letGo(current.Turn, now), now)
	end
end

--[[
	Turns a bolt until LetGo: 1 tightens it, -1 loosens it. Gives why not when
	it does not turn.
]]
function Module:Press(bolt: Bolt, sign: number): Refusal?
	self:LetGo()
	local turn: Bolting.Turn?, refusal: Refusal? = start(bolt, sign)
	if turn then
		held = { Bolt = bolt, Turn = turn }
	end
	return refusal
end

--[[
	Turns a bolt one step. Quick calls add up, and the bolt follows at the
	tool's speed.
]]
function Module:Scroll(bolt: Bolt, sign: number): Refusal?
	local current = scrolled
	if
		current
		and current.Bolt == bolt
		and current.Turn.Sign == sign
		and os.clock() < Bolting.endsAt(current.Turn)
	then
		current.Wanted += 1
		return nil
	end
	self:LetGo()
	local turn: Bolting.Turn?, refusal: Refusal? = start(bolt, sign)
	if turn then
		scrolled = { Bolt = bolt, Turn = turn, Wanted = 1 }
	end
	return refusal
end

--[[
	Tightens these bolts one after another, at the tool's speed, until LetGo
	or until all of them are tight.
]]
function Module:TightenAll(bolts: { Bolt })
	self:LetGo()
	rest = table.clone(bolts)
end

function Module:IsTighteningAll(): boolean
	return rest ~= nil
end

--[[
	Counts the steps done by now. It runs every frame of Work mode. Gives
	"Held" when it had to let go of the bolt in hand, because another player
	was quicker. Tighten all just takes the next one then.
]]
function Module:Step(now: number): Refusal?
	local refusal: Refusal? = if giveUpTaken() and rest == nil then "Held" else nil
	finishScrolled(now)
	Bolting.run(queue, now, onMoved, onEnded)
	goOn(now)
	return refusal
end

--[[
	Forgets every bolt. The server still finishes a step that has begun.
]]
function Module:Clear()
	self:LetGo()
	table.clear(queue)
	table.clear(guesses)
end

return Module
