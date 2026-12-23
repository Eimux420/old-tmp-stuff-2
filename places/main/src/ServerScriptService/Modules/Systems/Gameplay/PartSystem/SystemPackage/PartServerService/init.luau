--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const CarPart = require("@self/_CarPart")
const FitRules = require("./FitRules")
const PartConfig = require("./PartConfig")
const PartSharedService = require("./PartSharedService")

--[[
	Owns every part and every car's slots: who carries what, what is fitted
	where, and how far each bolt is turned. Clients only ask, through the five
	remotes in Init, and see the answer in the attributes PartSharedService
	describes. Everything a player asks for is checked here again, and a
	request that is not possible is dropped without an answer.
]]
local Module = setmetatable({}, PartSharedService)

-- Times a second the server counts bolt steps. The quickest step, with the
-- ratchet, takes a tenth of a second.
const UPDATE_HZ = 30
-- Who tells UseSystem that a player turns a bolt
const BOLTS = "Bolts"

type Slot = {
	Point: Attachment,
	CarPart: CarPart.CarPart?,
}

type Car = {
	Uid: string,
	Root: BasePart,
	Slots: { [string]: Slot? },
	IsFilled: FitRules.IsFilled,
}

const carParts: { [string]: CarPart.CarPart? } = {}
const cars: { [string]: Car? } = {}
const carried: { [Player]: CarPart.CarPart? } = {}
const queues: { [Player]: Bolting.Queue? } = {}
const tools: { [Player]: string? } = {}

local folder: Folder? = nil

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- A living player's root part.
local function bodyOf(player: Player): BasePart?
	local humanoid = humanoidOf(player)
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return humanoid.RootPart
end

-- The root part of a living player who is on their feet. Nobody works on a car
-- from a seat: a player who asks for a part as they sit down would drive off
-- with it in their hands.
local function standingBodyOf(player: Player): BasePart?
	local humanoid = humanoidOf(player)
	if humanoid == nil or humanoid.Sit then
		return nil
	end
	return bodyOf(player)
end

local function reaches(player: Player, position: Vector3): boolean
	local body = standingBodyOf(player)
	return body ~= nil and (body.Position - position).Magnitude <= PartConfig.Reach
end

-- Changes what a player has in their hands. A heavy part makes them slower.
local function setCarried(player: Player, carPart: CarPart.CarPart?)
	carried[player] = carPart
	if carPart then
		local partType = Parts.Types[carPart.Record.t]
		UseServerService:SetHands(player, if partType then partType.Mass else 0)
	else
		UseServerService:SetHands(player, nil)
	end
end

local function putInHands(player: Player, carPart: CarPart.CarPart, body: BasePart)
	setCarried(player, carPart)
	carPart:PutInHands(player, body)
end

local function putDown(player: Player)
	local carPart = carried[player]
	if carPart then
		setCarried(player, nil)
		carPart:PutDown(bodyOf(player))
	end
end

-- A part that is tight for the first time since it was fitted counts for
-- everyone who helped (file 01, section 5.4). In this test the same part
-- counts again every time, without the hour in between.
local function countFit(carPart: CarPart.CarPart)
	local helpers = carPart.Helpers
	if helpers == nil or Bolting.score(carPart:Bolts()) < 1 then
		return
	end
	carPart.Helpers = nil
	local partType = carPart.Record.t
	for player in helpers do
		local fits = PartSharedService:FitsOf(player, partType) + 1
		player:SetAttribute(PartSharedService:FitsAttribute(partType), fits)
	end
end

local function onMoved(job: Bolting.Job, step: number)
	local carPart = carParts[job.Uid]
	if carPart then
		carPart:SetStep(job.Bolt, step)
		local turner = carPart.TurnedBy[job.Bolt]
		if turner and carPart.Helpers then
			carPart.Helpers[turner] = true
		end
		countFit(carPart)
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
	local body = standingBodyOf(player)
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
	-- One more waits here than at the client. Messages do not all take the same
	-- time, so a turn can be over there and not here yet.
	if #queue > Bolting.MostTurns then
		return
	end
	local turner = carPart.TurnedBy[bolt]
	if turner ~= nil and turner ~= player then
		return
	end
	-- A part with others on it stays put, so its bolts only go tighter.
	if sign < 0 and #FitRules.sitsOn(slotId, car.IsFilled) > 0 then
		return
	end
	local step = Bolting.stepOf(carPart:Bolts(), bolt)
	local seconds = PartConfig.boltSeconds(tool, sign)
	if Bolting.push(queue, carPart.Record.u, bolt, step, sign, seconds, now) then
		carPart:SetTurner(bolt, player)
		UseServerService:SetState(player, BOLTS, "Bolting")
	end
end

local function stopTurn(player: Player, carPart: CarPart.CarPart, bolt: number, steps: number)
	local queue = queues[player]
	local last = if queue then queue[#queue] else nil
	if last and last.Uid == carPart.Record.u and last.Bolt == bolt then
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

local function emptySlotOf(car: Car, carPart: CarPart.CarPart)
	for _, slot in car.Slots do
		if slot and slot.CarPart == carPart then
			slot.CarPart = nil
		end
	end
end

local function partFolder(): Folder
	local current = folder
	if current then
		return current
	end
	local new = Instance.new("Folder")
	new.Name = "CarParts"
	new.Parent = workspace
	folder = new
	return new
end

-- Makes a part again whose model Roblox destroyed. A hacked client can take
-- one that deep out of the world before BringBackLost sees it.
local function makeAgain(carPart: CarPart.CarPart)
	for player, held in carried do
		if held == carPart then
			setCarried(player, nil)
		end
	end
	carPart.Model:Destroy()
	carPart.Record.at = PartSharedService.InWorld
	carPart.Record.b = nil
	Module:AddPart(carPart.Record, carPart.Spare)
end

--[[
	Takes over a car: a model whose PrimaryPart has one attachment for each
	slot. The slots in builtIn count as filled from the start, by parts this
	system does not have.
]]
function Module:AddCar(carUid: string, model: Model, builtIn: { string })
	local root = model.PrimaryPart
	assert(root, "a car needs a PrimaryPart with its slots")
	local slots: { [string]: Slot? } = {}
	for _, child in root:GetChildren() do
		if child:IsA("Attachment") then
			slots[child.Name] = { Point = child, CarPart = nil }
		end
	end
	cars[carUid] = {
		Uid = carUid,
		Root = root,
		Slots = slots,
		IsFilled = function(slotId: string): boolean
			local slot = slots[slotId]
			return (slot ~= nil and slot.CarPart ~= nil) or table.find(builtIn, slotId) ~= nil
		end,
	}
	model:SetAttribute("Uid", carUid)
	model:SetAttribute("BuiltIn", table.concat(builtIn, ","))
	CollectionService:AddTag(model, PartSharedService.CarTag)
end

--[[
	Takes over a part: its record, and the model that stands for it, as
	_CarPart describes it. It lies where the model is, or goes on the car when
	the record says so. Where the model is now is also where the part comes
	back to when it gets lost.
]]
function Module:AddPart(record: Types.PartRecord, model: Model)
	local carPart = CarPart.new(record, model, partFolder())
	carParts[record.u] = carPart
	local carUid, slotId = PartSharedService:ReadSlot(record.at)
	local car = if carUid then cars[carUid] else nil
	local slot = if car and slotId then car.Slots[slotId] else nil
	if car and slot then
		slot.CarPart = carPart
		carPart:PutInSlot(car.Uid, car.Root, slot.Point)
	elseif record.at == PartSharedService.InWorld then
		-- The server owns a loose part from the start. If it only took over from
		-- the nearest player at the first drop, the push that makes it fall
		-- would get lost.
		carPart:GoHome()
	end
end

--[[
	Whether the slot in this place (Shared/Places) is on a car here and empty.
]]
function Module:HasRoomAt(at: string): boolean
	local carUid, slotId = PartSharedService:ReadSlot(at)
	local car = if carUid then cars[carUid] else nil
	local slot = if car and slotId then car.Slots[slotId] else nil
	return car ~= nil and slot ~= nil and slot.CarPart == nil and car.Root:IsDescendantOf(workspace)
end

--[[
	Where a part is in the world, or nil when this system doesn't have it. For a
	lost one that is where it comes back to.
]]
function Module:FindPart(uid: string): CFrame?
	local carPart = carParts[uid]
	if carPart == nil then
		return nil
	end
	local isGone = carPart:IsDestroyed() or carPart:HasFallen()
	return if isGone then carPart.Home else carPart.Model:GetPivot()
end

--[[
	Takes a part away for good, also out of somebody's hands or off a car.
]]
function Module:RemovePart(uid: string)
	local carPart = carParts[uid]
	if carPart == nil then
		return
	end
	for player, held in carried do
		if held == carPart then
			setCarried(player, nil)
		end
	end
	for _, car in cars do
		if car then
			emptySlotOf(car, carPart)
		end
	end
	carParts[uid] = nil
	carPart.Model:Destroy()
	carPart.Spare:Destroy()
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
		putDown(player)
	end)
end

--[[
	Puts down what a leaving player carries, and forgets them.
]]
function Module:RemovePlayer(player: Player)
	stopTurning(player)
	putDown(player)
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
end

--[[
	Whether a player has a part in their hands. A seat asks this before it takes
	them.
]]
function Module:IsCarrying(player: Player): boolean
	return carried[player] ~= nil
end

--[[
	Takes a loose part in the hands, or a tool. Every player has all the tools
	in this test, and picking one up is how they switch. The real game uses
	your fastest one by itself.
]]
function Module:PickUp(player: Player, itemUid: string)
	if PartConfig.ToolById[itemUid] then
		tools[player] = itemUid
		player:SetAttribute("Tool", itemUid)
		return
	end
	local carPart = carParts[itemUid]
	if carPart == nil or carPart.Record.at ~= PartSharedService.InWorld or carried[player] then
		return
	end
	local body = bodyOf(player)
	if body and not carPart:IsDestroyed() and reaches(player, carPart.Root.Position) then
		putInHands(player, carPart, body)
	end
end

function Module:Drop(player: Player)
	if bodyOf(player) then
		putDown(player)
	end
end

--[[
	Puts the part in the player's hands in a slot in reach, with its bolts
	loose.
]]
function Module:Fit(player: Player, partUid: string, slotId: string)
	local carPart = carried[player]
	if carPart == nil or carPart.Record.u ~= partUid then
		return
	end
	local car, slot = findSlotNear(player, slotId)
	if car and slot and FitRules.check(carPart.Record.t, slotId, car.IsFilled) == "Fits" then
		setCarried(player, nil)
		slot.CarPart = carPart
		carPart.FittedBy = player
		carPart.FittedAt = os.clock()
		carPart.Helpers = {}
		carPart:PutInSlot(car.Uid, car.Root, slot.Point)
	end
end

--[[
	Takes a part off the car, into the hands. Its bolts have to be loose,
	unless the same player only just fitted it.
]]
function Module:LiftOff(player: Player, carUid: string, slotId: string)
	local body = bodyOf(player)
	local car, slot, carPart = findFitted(player, carUid, slotId)
	if body == nil or car == nil or slot == nil or carPart == nil or carried[player] then
		return
	end
	if #FitRules.sitsOn(slotId, car.IsFilled) > 0 then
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
	slot.CarPart = nil
	carPart.FittedBy = nil
	putInHands(player, carPart, body)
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
	if steps then
		stopTurn(player, carPart, bolt, steps)
	elseif mode == PartSharedService.Tighten then
		startTurn(player, car, slotId, carPart, bolt, 1)
	elseif mode == PartSharedService.Loosen then
		startTurn(player, car, slotId, carPart, bolt, -1)
	end
end

--[[
	Brings everything up to now: it counts the bolt steps everyone has done,
	stops a player who is no longer near their bolt or sits down, and puts down
	what a dead player carries.
]]
function Module:Update()
	local now = os.clock()
	for player, queue in queues do
		local job = if queue then queue[1] else nil
		if queue and job then
			local carPart = carParts[job.Uid]
			local isNear = carPart ~= nil and reaches(player, carPart.Root.Position)
			if isNear then
				Bolting.run(queue, now, onMoved, onEnded)
			end
			if not isNear or #queue == 0 then
				stopTurning(player)
			end
		end
	end
	for player in carried do
		if bodyOf(player) == nil then
			putDown(player)
		end
	end
end

--[[
	Puts every part that fell off the world, or is too far away, back where it
	started: parts are never lost (file 01, section 5.7).
]]
function Module:BringBackLost()
	-- Before the ground far below takes the player, and what they carry.
	for player, carPart in carried do
		if carPart and carPart:HasFallen() then
			putDown(player)
		end
	end
	for _, carPart in carParts do
		if carPart == nil or PartSharedService:ReadSlot(carPart.Record.at) then
			continue
		end
		if carPart:IsDestroyed() then
			makeAgain(carPart)
		elseif carPart.Record.at == PartSharedService.InWorld and carPart:IsLost() then
			carPart:GoHome()
		end
	end
end

function Module:Init()
	NetServerService:On("PickUp", function(player: Player, itemUid: string)
		self:PickUp(player, itemUid)
	end)
	-- The remote can also ask for a throw, which this test leaves out.
	NetServerService:On("Drop", function(player: Player)
		self:Drop(player)
	end)
	NetServerService:On("FitPart", function(player: Player, partUid: string, slotId: string)
		self:Fit(player, partUid, slotId)
	end)
	NetServerService:On("RemovePart", function(player: Player, carUid: string, slotId: string)
		self:LiftOff(player, carUid, slotId)
	end)
	NetServerService:On(
		"Bolt",
		function(player: Player, carUid: string, slotId: string, bolt: number, mode: string)
			self:Bolt(player, carUid, slotId, bolt, mode)
		end
	)
	Players.PlayerAdded:Connect(function(player: Player)
		self:AddPlayer(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		self:RemovePlayer(player)
	end)
	for _, player in Players:GetPlayers() do
		self:AddPlayer(player)
	end
end

function Module:Start()
	SchedulerSharedService:Every("PartUpdate", UPDATE_HZ, function()
		self:Update()
	end)
	SchedulerSharedService:Every("PartLost", 1, function()
		self:BringBackLost()
	end)
end

return Module
