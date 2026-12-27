--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const CrankDice = require("./CrankDice")
const EngineRevs = require("./EngineRevs")
const EngineSharedService = require("./EngineSharedService")
const EngineTwin = require("./EngineTwin")
const isNear = require("./isNear")

const FRAMES_A_SECOND = 60
-- A slider or a trigger moves every frame. All controls together may send 20
-- messages a second, and Start must always get through.
const SECONDS_BETWEEN_SENDS = 1 / 6
-- A press of Start this soon after the catch does nothing, or a driver who
-- hasn't noticed it catch would switch it off again.
const SECONDS_BEFORE_STOP = 1
-- How long the server gets to catch as well before it hears that the driver
-- has let go of Start.
const RELEASE_PATIENCE = 1
-- How often the server hears that Start is still held. It lets go of it for a
-- phone that has gone quiet.
const SECONDS_BETWEEN_CRANKS = 1
const SECONDS_BETWEEN_LOOKS = 0.2
-- The engine's dice roll every half second. Coughs that kept that beat would
-- sound like a clock, so each comes up to this much later.
const LATEST_COUGH = 0.35

export type Engine = {
	Model: Model,
	Seat: Seat,
	-- Whether this player is in the driver's seat.
	IsDriven: boolean,
	-- What to show and hear now: the driver's own copy on the driver's device,
	-- and the server's state on every other.
	State: ColdStart.State,
	Setup: ColdStart.Setup,
	Readings: ColdStart.Readings,
	Throttle: number,
	Rpm: number,
	-- Litres of petrol in the tank
	Fuel: number,
	-- When the cough that is due comes.
	CoughAt: number?,
	-- When this player moved the choke last, by os.clock. The choke helper doesn't count.
	ChokeMovedAt: number?,
	-- Which of the engines the server has put in this model it is.
	Version: number,
}

--[[
	Something an engine just did. Clear: a flooded engine is dry enough again.
	Renew: the server has put a fresh engine in the model.
]]
export type Moment =
	"Click"
	| "Crank"
	| "LetGo"
	| "Cough"
	| "Flood"
	| "Clear"
	| "Catch"
	| "Stall"
	| "SwitchOff"
	| "Renew"

--[[
	Something that follows one engine, such as its sound or its dashboard.
]]
export type Follower = {
	Step: (dt: number) -> (),
	Happen: ((moment: Moment) -> ())?,
	Destroy: (() -> ())?,
}

type Maker = {
	New: (engine: Engine) -> Follower,
	-- Studs from the camera to the engine up to which it is there
	Reach: number,
}
-- One of the followers of an engine, or nil while the engine is too far away
type Place = { Maker: Maker, Follower: Follower? }

-- What only the driver's device keeps.
type Driving = {
	Engine: Engine,
	Uid: string,
	Twin: EngineTwin.Twin,
	Dice: CrankDice.CrankDice,
	IsStartHeld: boolean,
	CrankSentAt: number,
	Throttle: number,
	-- When the server hears at the latest that Start was let go.
	ReleaseBy: number?,
	Outbox: { [string]: number },
	SentAt: number,
}

local Module = setmetatable({}, EngineSharedService)

const engines: { [Model]: Engine? } = {}
const places: { [Model]: { Place }? } = {}
const makers: { Maker } = {}
local driving: Driving? = nil

local function send(drive: Driving, control: string, value: number)
	NetClientService:Fire("CarControl", drive.Uid, control, value)
end

local function flush(drive: Driving)
	for control, value in drive.Outbox do
		send(drive, control, value)
	end
	table.clear(drive.Outbox)
	drive.SentAt = os.clock()
end

local function sendCrank(drive: Driving)
	drive.CrankSentAt = os.clock()
	send(drive, Module.CrankControl, 1)
end

local function sendRelease(drive: Driving)
	if drive.ReleaseBy ~= nil then
		drive.ReleaseBy = nil
		send(drive, Module.CrankControl, 0)
	end
end

local function startDriving(engine: Engine): Driving
	return {
		Engine = engine,
		Uid = Module:GetUid(engine.Model),
		Twin = EngineTwin.new(engine.State),
		Dice = CrankDice.new(Module:ReadSeed(engine.Model)),
		IsStartHeld = false,
		CrankSentAt = 0,
		Throttle = 0,
		ReleaseBy = nil,
		Outbox = {},
		SentAt = 0,
	}
end

local function isDriver(seat: Seat): boolean
	local character = Players.LocalPlayer.Character
	local occupant = seat.Occupant
	return character ~= nil and occupant ~= nil and occupant.Parent == character
end

local function stepDriving(drive: Driving, server: ColdStart.State, dt: number)
	local engine = drive.Engine
	drive.Twin = EngineTwin.step(
		drive.Twin,
		server,
		engine.Fuel,
		{ IsStartHeld = drive.IsStartHeld, Throttle = drive.Throttle, Rpm = engine.Rpm },
		engine.Setup,
		dt,
		function(chance: number): boolean
			return drive.Dice:Roll(chance)
		end
	)
	if drive.Twin.HasToStop then
		send(drive, Module.IgnitionControl, 0)
	end
	if EngineTwin.isCalm(drive.Twin) then
		-- A lost message can't leave the two on different dice for long.
		drive.Dice.Seed = Module:ReadSeed(engine.Model)
	end

	if drive.IsStartHeld and os.clock() - drive.CrankSentAt >= SECONDS_BETWEEN_CRANKS then
		sendCrank(drive)
	end
	local releaseBy = drive.ReleaseBy
	if releaseBy ~= nil then
		local hasServerCaught = server.Phase == "Running"
		local hasTwinCaught = drive.Twin.State.Phase == "Running"
		if hasServerCaught or not hasTwinCaught or os.clock() > releaseBy then
			sendRelease(drive)
		end
	end
	if next(drive.Outbox) ~= nil and os.clock() - drive.SentAt >= SECONDS_BETWEEN_SENDS then
		flush(drive)
	end
end

local function phaseMoment(old: ColdStart.Phase, new: ColdStart.Phase): Moment?
	if old == new then
		return nil
	elseif new == "Clicking" then
		return "Click"
	elseif new == "Cranking" then
		return "Crank"
	elseif new == "Running" then
		return "Catch"
	elseif new == "Stalled" then
		return "Stall"
	elseif old == "Running" then
		return "SwitchOff"
	else
		return "LetGo"
	end
end

local function placesOf(model: Model): { Place }
	return places[model] or {}
end

local function clear(place: Place)
	local follower = place.Follower
	place.Follower = nil
	if follower and follower.Destroy then
		follower.Destroy()
	end
end

-- Makes the followers that the camera has come near to, and takes away those that
-- are too far to see or hear.
local function updatePlaces(engine: Engine)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local distance = (camera.CFrame.Position - engine.Seat.Position).Magnitude
	for _, place in placesOf(engine.Model) do
		local didShow = place.Follower ~= nil
		local shows = isNear(distance, place.Maker.Reach, didShow)
		if shows and not didShow then
			place.Follower = place.Maker.New(engine)
		elseif didShow and not shows then
			clear(place)
		end
	end
end

local function tell(model: Model, moment: Moment)
	for _, place in placesOf(model) do
		local follower = place.Follower
		if follower and follower.Happen then
			follower.Happen(moment)
		end
	end
end

-- Tells the followers what the engine has done since it was old.
local function tellChanges(engine: Engine, old: ColdStart.State)
	local model, state = engine.Model, engine.State
	if state.Phase ~= "Cranking" then
		engine.CoughAt = nil
	elseif state.Coughs > old.Coughs then
		engine.CoughAt = os.clock() + LATEST_COUGH * math.random()
	end
	if engine.CoughAt ~= nil and os.clock() >= engine.CoughAt then
		engine.CoughAt = nil
		tell(model, "Cough")
	end
	if state.IsFlooded ~= old.IsFlooded then
		tell(model, if state.IsFlooded then "Flood" else "Clear")
	end
	local moment: Moment? = phaseMoment(old.Phase, state.Phase)
	if moment ~= nil then
		tell(model, moment)
	end
end

local function stepEngine(engine: Engine, dt: number)
	local model = engine.Model
	local server = Module:ReadState(model)
	local version = Module:ReadVersion(model)
	local isFresh = version ~= engine.Version
	engine.Version = version
	engine.Setup = Module:ReadSetup(model)
	engine.Fuel = Module:ReadFuel(model)
	engine.IsDriven = isDriver(engine.Seat)

	local drive = driving
	if engine.IsDriven and drive == nil then
		drive = startDriving(engine)
		driving = drive
	elseif not engine.IsDriven and drive ~= nil and drive.Engine == engine then
		drive = nil
		driving = nil
	end

	local old = engine.State
	if drive ~= nil and drive.Engine == engine then
		if isFresh then
			drive.Twin = EngineTwin.new(server)
			if drive.IsStartHeld then
				-- Start was pressed before the fresh engine got here, and the
				-- server may be cranking it by now.
				drive.IsStartHeld = false
				drive.ReleaseBy = os.clock()
			end
		end
		stepDriving(drive, server, dt)
		engine.State = drive.Twin.State
		engine.Throttle = drive.Throttle
	else
		engine.State = server
		engine.Throttle = Module:ReadThrottle(model)
	end

	local state = engine.State
	engine.Readings = ColdStart.read(state, engine.Setup.Oil, engine.Setup.Weather)
	engine.Rpm = EngineRevs.step(
		engine.Rpm,
		state,
		engine.Readings,
		engine.Throttle,
		math.clamp(2 * math.noise(os.clock() * 2.3), -1, 1),
		dt,
		-- The server knows it from the driver's device.
		if engine.IsDriven then Module:ReadWheels(model, engine.Throttle) else Module:ReadRpm(model)
	)

	updatePlaces(engine)
	if isFresh then
		tell(model, "Renew")
	else
		tellChanges(engine, old)
	end
	for _, place in placesOf(model) do
		if place.Follower then
			place.Follower.Step(dt)
		end
	end
end

local function addPlace(engine: Engine, maker: Maker)
	local list = placesOf(engine.Model)
	places[engine.Model] = list
	table.insert(list, { Maker = maker, Follower = nil })
end

local function waitForSeatAsync(model: Model): Seat?
	local seat = Module:FindSeat(model)
	-- A model that streams out keeps its tag, but it is in no world any more. It
	-- comes here again when it is back.
	while seat == nil and model:IsDescendantOf(workspace) do
		task.wait(SECONDS_BETWEEN_LOOKS)
		seat = Module:FindSeat(model)
	end
	return seat
end

local function addAsync(model: Model)
	local seat = waitForSeatAsync(model)
	if seat == nil or engines[model] ~= nil or not model:IsDescendantOf(workspace) then
		return
	end
	local state = Module:ReadState(model)
	local setup = Module:ReadSetup(model)
	local engine: Engine = {
		Model = model,
		Seat = seat,
		IsDriven = false,
		State = state,
		Setup = setup,
		Readings = ColdStart.read(state, setup.Oil, setup.Weather),
		Throttle = 0,
		Rpm = Module:ReadRpm(model),
		Fuel = Module:ReadFuel(model),
		CoughAt = nil,
		Version = Module:ReadVersion(model),
	}
	engines[model] = engine
	for _, maker in makers do
		addPlace(engine, maker)
	end
end

local function remove(model: Model)
	local list = placesOf(model)
	local engine = engines[model]
	places[model] = nil
	engines[model] = nil
	if driving ~= nil and driving.Engine == engine then
		driving = nil
	end
	for _, place in list do
		clear(place)
	end
end

--[[
	Gives every engine, now and later, a follower of its own while the camera is
	within reach of it, in studs. Followers step after their engine, once a frame.
]]
function Module:Follow(reach: number, newFollower: (engine: Engine) -> Follower)
	local maker: Maker = { New = newFollower, Reach = reach }
	table.insert(makers, maker)
	for _, engine in engines :: { [Model]: Engine } do
		addPlace(engine, maker)
	end
end

--[[
	The engine this player is in the driver's seat of.
]]
function Module:GetDriven(): Engine?
	return if driving then driving.Engine else nil
end

--[[
	Whether the engine in a model turns its wheels now, or nil for a model without
	one. While the driver holds Start their foot is on the clutch, or an engine
	that catches with the gas down would jump away.
]]
function Module:IsPulling(model: Model): boolean?
	local engine = engines[model]
	if not engine then
		local isKnown = CollectionService:HasTag(model, Module.Tag)
		return if isKnown then Module:ReadState(model).Phase == "Running" else nil
	end
	local drive = driving
	local isHeld = drive ~= nil and drive.Engine == engine and drive.IsStartHeld
	return engine.State.Phase == "Running" and not isHeld
end

--[[
	Whether the ignition is on. It has no key of its own: a driver who touches
	the choke or Start has turned it.
]]
function Module:IsIgnitionOn(engine: Engine): boolean
	local phase = engine.State.Phase
	if phase == "Off" or phase == "Stalled" then
		local isTouched = phase == "Stalled" or engine.State.Choke > 0
		return engine.Seat.Occupant ~= nil and isTouched
	end
	return true
end

--[[
	Whether Start reads Stop: the engine runs, and has done for a moment.
]]
function Module:CanStop(): boolean
	local state = if driving then driving.Twin.State else nil
	return state ~= nil and state.Phase == "Running" and state.RunTime >= SECONDS_BEFORE_STOP
end

--[[
	Cranks the engine, or switches it off once Start reads Stop. Returns whether
	Start is held now, which it isn't after a stop.
]]
function Module:PressStart(): boolean
	local drive = driving
	if drive == nil or drive.IsStartHeld then
		return drive ~= nil
	end
	if drive.Twin.State.Phase == "Running" then
		if Module:CanStop() then
			sendRelease(drive)
			send(drive, Module.IgnitionControl, 0)
			drive.Twin = EngineTwin.switchOff(drive.Twin)
		end
		return false
	end
	sendRelease(drive)
	flush(drive)
	sendCrank(drive)
	drive.Dice:StartCrank()
	drive.IsStartHeld = true
	return true
end

function Module:ReleaseStart()
	local drive = driving
	if drive == nil or not drive.IsStartHeld then
		return
	end
	drive.IsStartHeld = false
	drive.ReleaseBy = os.clock() + RELEASE_PATIENCE
end

--[[
	Sets how far out the choke is, from 0 to 100.
]]
function Module:SetChoke(choke: number)
	local drive = driving
	if drive ~= nil and drive.Twin.State.Choke ~= choke then
		drive.Twin = EngineTwin.setChoke(drive.Twin, choke)
		drive.Engine.ChokeMovedAt = os.clock()
		drive.Outbox[Module.ChokeControl] = choke
	end
end

function Module:SetThrottle(throttle: number)
	local drive = driving
	if drive ~= nil and drive.Throttle ~= throttle then
		drive.Throttle = throttle
		drive.Outbox[Module.ThrottleControl] = throttle
	end
end

--[[
	Sends one of the controls the game has added on the server.
]]
function Module:SendControl(control: string, value: number)
	local drive = driving
	if drive ~= nil then
		drive.Outbox[control] = value
	end
end

function Module:Start()
	CollectionService:GetInstanceAddedSignal(Module.Tag):Connect(function(instance: Instance)
		if instance:IsA("Model") then
			addAsync(instance)
		end
	end)
	CollectionService:GetInstanceRemovedSignal(Module.Tag):Connect(function(instance: Instance)
		if instance:IsA("Model") then
			remove(instance)
		end
	end)
	for _, instance in CollectionService:GetTagged(Module.Tag) do
		if instance:IsA("Model") then
			task.spawn(addAsync, instance)
		end
	end
	SchedulerSharedService:Every("EngineClient", FRAMES_A_SECOND, function(dt: number)
		for _, engine in engines :: { [Model]: Engine } do
			stepEngine(engine, dt)
		end
	end)
end

return Module
