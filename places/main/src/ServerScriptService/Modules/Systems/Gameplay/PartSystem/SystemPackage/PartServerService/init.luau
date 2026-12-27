--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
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
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
const PlayerBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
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
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const CarPart = require("@self/_CarPart")
const FitRules = require("./FitRules")
const KnowHow = require("@self/_KnowHow")
const PartConfig = require("./PartConfig")
const PartSharedService = require("./PartSharedService")

--[[
	Owns every car's slots and the parts in them: what is fitted where, and how
	far each bolt is turned. A part that is on no car belongs to ItemSystem, which
	also does the carrying. Clients only ask, through the three remotes in Init,
	and see the answer in the attributes PartSharedService describes. Everything
	a player asks for is checked here again, and a request that is not possible
	is dropped without an answer.
]]
local Module = setmetatable({}, PartSharedService)

-- With a car's id and a slot's: a part went on it or came off, or its bolts
-- became tight, or are not tight any more.
Module.SlotChanged = Signal.new() :: Signal.Signal<string, string>

-- Times a second the server counts bolt steps. The quickest step, with the
-- ratchet, takes a tenth of a second.
const UPDATE_HZ = 30
-- Who tells UseSystem that a player turns a bolt
const BOLTS = "Bolts"

type Slot = {
	Point: Attachment,
	CarPart: CarPart.CarPart?,
}

-- A car, or an engine stand: parts go on both in the same way.
type Car = {
	Uid: string,
	IsStand: boolean,
	Model: Model,
	Slots: { [string]: Slot? },
	IsFilled: FitRules.IsFilled,
	-- The slots whose parts carry the car
	Held: { string },
}

-- The fitted ones, by their id
const carParts: { [string]: CarPart.CarPart? } = {}
const cars: { [string]: Car? } = {}
const queues: { [Player]: Bolting.Queue? } = {}
const tools: { [Player]: string? } = {}

local function reaches(player: Player, position: Vector3): boolean
	return PlayerBody.reaches(player, position, PartConfig.Reach)
end

-- A part that is tight for the first time since it was fitted counts for
-- everyone who helped (file 01, section 5.4).
local function countFit(carPart: CarPart.CarPart)
	local helpers = carPart.Helpers
	if helpers == nil or not carPart:IsTight() then
		return
	end
	carPart.Helpers = nil
	local record = carPart.Item.Record
	if ItemSharedService:StateOf(record.c) == "broken" then
		-- Or the first whole one would come without Halvor's card.
		return
	end
	for player in helpers do
		KnowHow:Count(player, record.t, record.u)
	end
end

local function sayChanged(at: string)
	local carUid, slotId = PartSharedService:ReadSlot(at)
	if carUid and slotId then
		Module.SlotChanged:Fire(carUid, slotId)
	end
end

-- A part that others sit on, or that carries the car, stays put.
local function isStuck(car: Car, slotId: string): boolean
	return #FitRules.sitsOn(slotId, car.IsFilled) > 0 or table.find(car.Held, slotId) ~= nil
end

-- Whether a step would loosen a part that stays put by now. Its turn can be from
-- before somebody put a wheel on it, or let the car down.
local function isTooLate(carPart: CarPart.CarPart, bolt: number, step: number): boolean
	local carUid, slotId = PartSharedService:ReadSlot(carPart.Item.Record.at)
	local car = if carUid then cars[carUid] else nil
	return car ~= nil
		and slotId ~= nil
		and step < Bolting.stepOf(carPart:Bolts(), bolt)
		and isStuck(car, slotId)
end

local function onMoved(job: Bolting.Job, step: number)
	local carPart = carParts[job.Uid]
	if carPart and not isTooLate(carPart, job.Bolt, step) then
		local wasTight = carPart:IsTight()
		carPart:SetStep(job.Bolt, step)
		local turner = carPart.TurnedBy[job.Bolt]
		if turner and carPart.Helpers then
			carPart.Helpers[turner] = true
		end
		countFit(carPart)
		if carPart:IsTight() ~= wasTight then
			sayChanged(carPart.Item.Record.at)
		end
	end
end

local function onEnded(job: Bolting.Job, queue: Bolting.Queue)
	for _, other in queue do
		if other.Uid == job.Uid and other.Bolt == job.Bolt then
			return
		end
	end
	local carPart = carParts[job.Uid]
	if carPart then
		carPart:SetTurner(job.Bolt, nil)
	end
end

-- Takes a player's hands off every bolt, at the last step that is done.
local function stopTurning(player: Player)
	local queue = queues[player]
	if queue == nil then
		return
	end
	while queue[1] do
		local job = table.remove(queue, 1) :: Bolting.Job
		onEnded(job, queue)
	end
	UseServerService:SetState(player, BOLTS, nil)
end

-- The part in a slot, when it is there and the player is near it.
local function findFitted(
	player: Player,
	carUid: string,
	slotId: string
): (Car?, Slot?, CarPart.CarPart?)
	local car = cars[carUid]
	local slot = if car then car.Slots[slotId] else nil
	if car == nil or slot == nil or slot.CarPart == nil then
		return nil, nil, nil
	end
	if not reaches(player, slot.Point.WorldPosition) then
		return nil, nil, nil
	end
	return car, slot, slot.CarPart
end

-- The nearest car whose slot of this kind is in reach. FitPart names no car,
-- and two cars may stand side by side.
local function findSlotNear(player: Player, slotId: string): (Car?, Slot?)
	local body = PlayerBody.standing(player)
	if body == nil then
		return nil, nil
	end
	local best: Car?, bestSlot: Slot? = nil, nil
	local nearest = PartConfig.Reach
	for _, car in cars do
		local slot = if car then car.Slots[slotId] else nil
		if slot then
			local distance = (slot.Point.WorldPosition - body.Position).Magnitude
			if distance <= nearest then
				best, bestSlot, nearest = car, slot, distance
			end
		end
	end
	return best, bestSlot
end

-- Whether the player just fitted this part, so they may take it back.
local function canUndo(player: Player, carPart: CarPart.CarPart): boolean
	local since = os.clock() - carPart.FittedAt
	return carPart.FittedBy == player and since <= PartConfig.UndoTime + PartConfig.UndoSlack
end

local function startTurn(
	player: Player,
	car: Car,
	slotId: string,
	carPart: CarPart.CarPart,
	bolt: number,
	sign: number
)
	local queue = queues[player]
	local tool = PartConfig.ToolById[tools[player] or ""]
	if queue == nil or tool == nil then
		return
	end
	-- What is done by now makes room for the next bolt.
	local now = os.clock()
	Bolting.run(queue, now, onMoved, onEnded)
	if #queue == 0 then
		-- The new turn can be refused below, and Update skips an empty queue.
		UseServerService:SetState(player, BOLTS, nil)
	end
	-- One more waits here than at the client. Messages do not all take the same
	-- time, so a turn can be over there and not here yet.
	if #queue > Bolting.MostTurns then
		return
	end
	local turner = carPart.TurnedBy[bolt]
	if turner ~= nil and turner ~= player then
		return
	end
	-- The bolts of a part that stays put only go tighter.
	if sign < 0 and isStuck(car, slotId) then
		return
	end
	local step = Bolting.stepOf(carPart:Bolts(), bolt)
	local seconds = PartConfig.boltSeconds(tool, sign) * PartSharedService:SlownessOf(player)
	if Bolting.push(queue, carPart.Item.Record.u, bolt, step, sign, seconds, now) then
		carPart:SetTurner(bolt, player)
		UseServerService:SetState(player, BOLTS, "Bolting")
	end
end

local function stopTurn(player: Player, carPart: CarPart.CarPart, bolt: number, steps: number)
	local queue = queues[player]
	local last = if queue then queue[#queue] else nil
	if last and last.Uid == carPart.Item.Record.u and last.Bolt == bolt then
		Bolting.stopAfter(last.Turn, steps, os.clock())
	end
end

-- The lowest number no player here has. Clients pick each player's colour by it.
local function freeCrewNumber(): number
	local taken: { [number]: boolean? } = {}
	for _, player in Players:GetPlayers() do
		local number = player:GetAttribute("CrewNumber")
		if typeof(number) == "number" then
			taken[number] = true
		end
	end
	local number = 1
	while taken[number] do
		number += 1
	end
	return number
end

-- Puts a thing in the slot that this place names. The slot has to be free.
local function fitAt(item: ItemServerService.Item, at: string): CarPart.CarPart
	local carUid, slotId = PartSharedService:ReadSlot(at)
	local car = if carUid then cars[carUid] else nil
	local slot = if car and slotId then car.Slots[slotId] else nil
	assert(car and slot and slot.CarPart == nil, `there is no free slot {at}`)
	ItemServerService:ShapeFor(item, slot.Point.Name)
	local carPart = CarPart.new(item, at, slot.Point)
	slot.CarPart = carPart
	carParts[item.Record.u] = carPart
	sayChanged(at)
	return carPart
end

-- Empties the slot of a thing that is fitted.
local function takeOff(item: ItemServerService.Item)
	local uid = item.Record.u
	local carPart = carParts[uid]
	if carPart == nil then
		return
	end
	carParts[uid] = nil
	for _, car in cars do
		if car == nil then
			continue
		end
		for _, slot in car.Slots do
			if slot and slot.CarPart == carPart then
				slot.CarPart = nil
				Module.SlotChanged:Fire(car.Uid, slot.Point.Name)
			end
		end
	end
end

-- Forgets a car. Its parts wait for it to come back, or lie down.
local function removeCar(car: Car)
	if cars[car.Uid] ~= car then
		return
	end
	cars[car.Uid] = nil
	for _, slot in car.Slots do
		local carPart = if slot then slot.CarPart else nil
		if carPart then
			carParts[carPart.Item.Record.u] = nil
			ItemServerService:LoseCar(carPart.Item)
		end
	end
end

-- The slots on any part of a model, by their id
local function findSlots(model: Model): { [string]: Slot? }
	local slots: { [string]: Slot? } = {}
	for _, point in model:GetDescendants() do
		if point:IsA("Attachment") and Parts.Slots[point.Name] then
			assert(slots[point.Name] == nil, `{model.Name} has two places for {point.Name}`)
			slots[point.Name] = { Point = point, CarPart = nil }
		end
	end
	return slots
end

local function placeOf(car: Car, slotId: string): string
	return if car.IsStand
		then PartSharedService:AtStand(car.Uid, slotId)
		else PartSharedService:AtSlot(car.Uid, slotId)
end

-- Whoever may not reads why, because the bolt turned on their own screen already.
local function mayWork(player: Player, action: Permissions.Action, carUid: string): boolean
	local isAllowed, why = Permissions:May(player, action, ThingId.farmOf(carUid))
	if not isAllowed and why then
		HudServerService:Refuse(player, why)
	end
	return isAllowed
end

local function add(carUid: string, model: Model, builtIn: { string }, isStand: boolean)
	local slots = findSlots(model)
	local old = cars[carUid]
	if old then
		removeCar(old)
	end
	local car: Car = {
		Uid = carUid,
		IsStand = isStand,
		Model = model,
		Slots = slots,
		Held = {},
		IsFilled = function(slotId: string): boolean
			local slot = slots[slotId]
			return (slot ~= nil and slot.CarPart ~= nil) or table.find(builtIn, slotId) ~= nil
		end,
	}
	cars[carUid] = car
	model:SetAttribute("Uid", carUid)
	model:SetAttribute("BuiltIn", table.concat(builtIn, ","))
	model:SetAttribute("Held", "")
	for _, slot in slots :: { [string]: Slot } do
		slot.Point:SetAttribute("Car", carUid)
		CollectionService:AddTag(slot.Point, PartSharedService.SlotTag)
	end
	CollectionService:AddTag(model, PartSharedService.CarTag)
	model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(workspace) then
			removeCar(car)
		end
	end)
	ItemServerService:ShowWaiting()
end

--[[
	Takes over a car, or anything else that parts go on: a model that has an
	attachment with the slot's id as its name for each slot, on any of its parts.
	The slots in builtIn count as filled from the start, by parts this system
	does not have.
]]
function Module:AddCar(carUid: string, model: Model, builtIn: { string })
	add(carUid, model, builtIn, false)
end

--[[
	Takes over an engine stand. It is a car to everything here, also to
	RemoveCar, and only the place in the records says "stand".
]]
function Module:AddStand(standUid: string, model: Model, builtIn: { string })
	add(standUid, model, builtIn, true)
end

--[[
	Forgets a car, and nothing of any other one. Call it before the model goes.
	Parts of an open farm that are still on it wait until it comes back.
]]
function Module:RemoveCar(carUid: string)
	local car = cars[carUid]
	if car then
		removeCar(car)
	end
end

--[[
	Says which slots' parts carry the car now. They can't come off, and their
	bolts only go tighter.
]]
function Module:HoldParts(carUid: string, slotIds: { string })
	local car = cars[carUid]
	assert(car, `there is no car {carUid}`)
	car.Held = table.clone(slotIds)
	car.Model:SetAttribute("Held", table.concat(slotIds, ","))
end

--[[
	Says whether something is in the way of a slot's bolts, such as a shut door.
	Nobody is offered to work on them then.
]]
function Module:Cover(carUid: string, slotId: string, isCovered: boolean)
	local car = cars[carUid]
	local slot = if car then car.Slots[slotId] else nil
	assert(slot, `there is no slot {slotId} on {carUid}`)
	slot.Point:SetAttribute("Covered", if isCovered then true else nil)
end

--[[
	The id of the part in this slot, or nil.
]]
function Module:PartIn(carUid: string, slotId: string): string?
	local car = cars[carUid]
	local slot = if car then car.Slots[slotId] else nil
	local carPart = if slot then slot.CarPart else nil
	return if carPart then carPart.Item.Record.u else nil
end

--[[
	Whether a part is in this slot with all its bolts tight.
]]
function Module:IsTight(carUid: string, slotId: string): boolean
	local car = cars[carUid]
	local slot = if car then car.Slots[slotId] else nil
	local carPart = if slot then slot.CarPart else nil
	return carPart ~= nil and carPart:IsTight()
end

--[[
	Sets which drawer of a player's record keeps their Know-how.
]]
function Module:UseKnowHow(drawer: SaveTypes.Drawer<{ [string]: number }>)
	KnowHow:Use(drawer)
end

--[[
	Takes over a part: its record, and the model that stands for it, as
	_CarPart describes it. It lies where the model is, or goes on the car when
	the record says so.
]]
function Module:AddPart(record: Types.PartRecord, model: Model)
	CarPart.check(record.t, model)
	local item = ItemServerService:Adopt(record, model)
	if PartSharedService:ReadSlot(record.at) then
		fitAt(item, record.at)
	end
end

--[[
	Whether the slot in this place (Shared/Places) is on a car here and empty.
]]
function Module:HasRoomAt(at: string): boolean
	local carUid, slotId = PartSharedService:ReadSlot(at)
	local car = if carUid then cars[carUid] else nil
	local slot = if car and slotId then car.Slots[slotId] else nil
	return car ~= nil
		and slotId ~= nil
		and placeOf(car, slotId) == at
		and slot ~= nil
		and slot.CarPart == nil
		and car.Model:IsDescendantOf(workspace)
end

--[[
	Lets a player join in, with the first tool in hand.
]]
function Module:AddPlayer(player: Player)
	queues[player] = {}
	tools[player] = PartConfig.FirstTool
	player:SetAttribute("Tool", PartConfig.FirstTool)
	player:SetAttribute("CrewNumber", freeCrewNumber())
	player.CharacterRemoving:Connect(function()
		stopTurning(player)
	end)
end

--[[
	Forgets a leaving player.
]]
function Module:RemovePlayer(player: Player)
	stopTurning(player)
	for _, carPart in carParts do
		if carPart and carPart.FittedBy == player then
			carPart.FittedBy = nil
		end
		if carPart and carPart.Helpers then
			carPart.Helpers[player] = nil
		end
	end
	queues[player] = nil
	tools[player] = nil
	KnowHow:Forget(player)
end

--[[
	Whether a player has a part in their hands. A seat asks this before it takes
	them.
]]
function Module:IsCarrying(player: Player): boolean
	return ItemServerService:GetCarried(player) ~= nil
end

-- VehicleSystem still asks here. ItemServerService has the hands now, so these
-- two and IsCarrying go once it asks there.
function Module:PickUp(player: Player, uid: string)
	ItemServerService:PickUp(player, uid)
end

function Module:Drop(player: Player)
	ItemServerService:Drop(player)
end

--[[
	Puts a tool in a player's hand. In Phase 1 everybody only has the wrench. The
	real game will use your fastest one by itself.
]]
function Module:SetTool(player: Player, toolId: string)
	assert(PartConfig.ToolById[toolId], `there is no tool {toolId}`)
	tools[player] = toolId
	player:SetAttribute("Tool", toolId)
end

--[[
	Puts the part in the player's hands in a slot in reach, with its bolts
	loose.
]]
function Module:Fit(player: Player, partUid: string, slotId: string)
	local item = ItemServerService:GetCarried(player)
	if item == nil or item.Record.u ~= partUid or item:IsDestroyed() then
		return
	end
	local car, slot = findSlotNear(player, slotId)
	if car == nil or slot == nil or not mayWork(player, "Fit", car.Uid) then
		return
	end
	if FitRules.check(item.Record.t, slotId, car.IsFilled) == "Fits" then
		-- Before the hands are empty, so a model that can't be fitted stays there
		CarPart.check(item.Record.t, item.Model)
		ItemServerService:TakeFromHands(player)
		local carPart = fitAt(item, placeOf(car, slotId))
		carPart.FittedBy = player
		carPart.FittedAt = os.clock()
		carPart.Helpers = {}
		ItemServerService.Moved:Fire(partUid, item.Record.at, player)
	end
end

--[[
	Takes a part off the car, into the hands. Its bolts have to be loose,
	unless the same player only just fitted it.
]]
function Module:LiftOff(player: Player, carUid: string, slotId: string)
	local car, slot, carPart = findFitted(player, carUid, slotId)
	if car == nil or slot == nil or carPart == nil or ItemServerService:GetCarried(player) then
		return
	end
	if isStuck(car, slotId) or not mayWork(player, "Loosen", carUid) then
		return
	end
	for _, turner in carPart.TurnedBy do
		if turner ~= player then
			return
		end
	end
	local bolts = carPart:Bolts()
	local isBolted = #bolts > 0 and Bolting.score(bolts) > 0
	if isBolted and not canUndo(player, carPart) then
		return
	end
	stopTurning(player)
	takeOff(carPart.Item)
	ItemServerService:PutInHands(player, carPart.Item)
end

--[[
	Starts or ends a turn of one bolt. mode is one of PartSharedService's.
]]
function Module:Bolt(player: Player, carUid: string, slotId: string, bolt: number, mode: string)
	local car, _, carPart = findFitted(player, carUid, slotId)
	if car == nil or carPart == nil or bolt > #carPart:Bolts() then
		return
	end
	local steps = PartSharedService:ReadStop(mode)
	local action: Permissions.Action = if mode == PartSharedService.Loosen then "Loosen" else "Fit"
	if steps then
		stopTurn(player, carPart, bolt, steps)
	elseif not mayWork(player, action, carUid) then
		return
	elseif mode == PartSharedService.Tighten then
		startTurn(player, car, slotId, carPart, bolt, 1)
	elseif mode == PartSharedService.Loosen then
		startTurn(player, car, slotId, carPart, bolt, -1)
	end
end

--[[
	Brings everything up to now: it counts the bolt steps everyone has done,
	and stops a player who is no longer near their bolt or sits down.
]]
function Module:Update()
	local now = os.clock()
	for player, queue in queues do
		local job = if queue then queue[1] else nil
		if queue and job then
			local carPart = carParts[job.Uid]
			local isNear = carPart ~= nil and reaches(player, carPart.Item.Root.Position)
			if isNear then
				Bolting.run(queue, now, onMoved, onEnded)
			end
			if not isNear or #queue == 0 then
				stopTurning(player)
			end
		end
	end
end

function Module:Init()
	ItemServerService:SetFitter({
		HasRoomAt = function(at: string): boolean
			return Module:HasRoomAt(at)
		end,
		Fit = function(item: ItemServerService.Item)
			fitAt(item, item.Record.at)
		end,
		TakeOff = takeOff,
	})
	NetServerService:On("FitPart", function(player: Player, partUid: string, slotId: string)
		Module:Fit(player, partUid, slotId)
	end)
	NetServerService:On("RemovePart", function(player: Player, carUid: string, slotId: string)
		Module:LiftOff(player, carUid, slotId)
	end)
	NetServerService:On(
		"Bolt",
		function(player: Player, carUid: string, slotId: string, bolt: number, mode: string)
			Module:Bolt(player, carUid, slotId, bolt, mode)
		end
	)
	SaveServerService.FarmOpened:Connect(function(_farmId: string, owner: Player)
		KnowHow:Open(owner)
	end)
	Players.PlayerAdded:Connect(function(player: Player)
		Module:AddPlayer(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		Module:RemovePlayer(player)
	end)
	for _, player in Players:GetPlayers() do
		Module:AddPlayer(player)
	end
end

function Module:Start()
	SchedulerSharedService:Every("PartUpdate", UPDATE_HZ, function()
		Module:Update()
	end)
end

return Module
