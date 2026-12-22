--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

const FitRules = require("./FitRules")
const PartConfig = require("./PartConfig")
const PartSharedService = require("./PartSharedService")

-- Times a second the server counts bolt steps. The quickest step, with the
-- ratchet, takes a tenth of a second.
const BOLT_HZ = 30
-- An item this far below the ground, or this far from where it started, goes
-- back there: parts are never lost (file 01, section 5.7).
const LOST_DEPTH = 20
const LOST_DISTANCE = 90
-- Where an item sits in the hands when its model does not say.
const HOLD = CFrame.new(0, -0.2, -2)
-- Where an item is put down when there is no room in front of the player:
-- behind them, where they came from.
const BEHIND = CFrame.new(0, 0, 3)

type Item = {
	-- What a farm's save holds. It changes first, then the model follows.
	Record: Types.PartRecord,
	Model: Model,
	Root: BasePart,
	Mount: CFrame, -- the point that goes on the slot, from the root
	Hold: CFrame, -- where it sits in the hands, from the character's root
	Home: CFrame,
	Solids: { BasePart }, -- the parts that collide while it lies around
	-- What holds it to the hands or to the car.
	Joint: Instance?,
	TurnedBy: { [number]: Player }, -- by bolt
	FittedBy: Player?,
	FittedAt: number,
	-- Who has turned its bolts since it was fitted, or nil once that fit has
	-- counted.
	Helpers: { [Player]: true }?,
}

type Slot = {
	Point: Attachment,
	Item: Item?,
}

type Car = {
	Uid: string,
	Root: BasePart,
	Slots: { [string]: Slot? },
	IsFilled: FitRules.IsFilled,
}

--[[
	Owns every part and every car's slots: who carries what, what is fitted
	where, and how far each bolt is turned. Clients only ask, through the five
	remotes in Init, and see the answer in the attributes PartSharedService
	describes. Everything a player asks for is checked here again, and a
	request that is not possible is dropped without an answer.
]]
local Module = {}
Module.__index = Module

const items: { [string]: Item } = {}
const cars: { [string]: Car } = {}
const carried: { [Player]: Item } = {}
const queues: { [Player]: Bolting.Queue } = {}
const tools: { [Player]: string } = {}

local folder: Folder? = nil

-- A living player's root part.
local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return humanoid.RootPart
end

local function reaches(player: Player, position: Vector3): boolean
	local root = rootOf(player)
	return root ~= nil and (root.Position - position).Magnitude <= PartConfig.REACH
end

-- Writes the record's place and bolts to the model, for the clients.
local function show(item: Item)
	item.Model:SetAttribute("At", item.Record.at)
	item.Model:SetAttribute("Bolts", item.Record.b)
end

local function setSolid(item: Item, isSolid: boolean)
	for _, part in item.Solids do
		part.CanCollide = isSolid
	end
	for _, part in item.Model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Massless = not isSolid
		end
	end
end

-- An item with no speed at all stays asleep and hangs in the air when its
-- player stands still. FALL_SPEED wakes it.
local function setFree(item: Item, velocity: Vector3)
	item.Root.AssemblyLinearVelocity = velocity - Vector3.yAxis * PartConfig.FALL_SPEED
	item.Root.AssemblyAngularVelocity = Vector3.zero
end

local function letGoOfJoint(item: Item)
	if item.Joint then
		item.Joint:Destroy()
		item.Joint = nil
	end
end

-- Weld, not WeldConstraint, for the hands: it says where the item goes,
-- wherever the character is by now.
local function putInHands(player: Player, item: Item, root: BasePart)
	letGoOfJoint(item)
	carried[player] = item
	item.Record.at = PartSharedService:AtHands(player.UserId)
	item.Record.b = nil
	setSolid(item, false)
	item.Model:PivotTo(root.CFrame * item.Hold)
	local weld = Instance.new("Weld")
	weld.Name = "Hold"
	weld.Part0 = root
	weld.Part1 = item.Root
	weld.C0 = item.Hold
	weld.Parent = item.Root
	item.Joint = weld
	show(item)
end

-- Whether an item can be put down here without ending up in something solid.
local function hasRoom(item: Item, place: CFrame): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignored: { Instance } = { item.Model }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignored
	params.RespectCanCollide = true
	local size = item.Model:GetExtentsSize() * 0.9
	return #workspace:GetPartBoundsInBox(place, size, params) == 0
end

local function putDown(player: Player, isThrown: boolean)
	local item: Item? = carried[player]
	if item == nil then
		return
	end
	carried[player] = nil
	letGoOfJoint(item)
	item.Record.at = PartSharedService.IN_WORLD

	local velocity = Vector3.zero
	local root = rootOf(player)
	if root then
		local place = root.CFrame * item.Hold
		if not hasRoom(item, place) then
			place = root.CFrame * BEHIND
		end
		item.Model:PivotTo(place)
		velocity = root.AssemblyLinearVelocity
		if velocity.Magnitude > PartConfig.MAX_DROP_SPEED then
			velocity = velocity.Unit * PartConfig.MAX_DROP_SPEED
		end
		if isThrown then
			velocity += root.CFrame.LookVector * PartConfig.THROW_SPEED
			velocity += Vector3.yAxis * PartConfig.THROW_LIFT
		end
	end
	setSolid(item, true)
	-- The server keeps it, so no client can fling it.
	item.Root:SetNetworkOwner(nil)
	setFree(item, velocity)
	show(item)
end

local function putInSlot(item: Item, car: Car, slotId: string, slot: Slot)
	letGoOfJoint(item)
	slot.Item = item
	item.Record.at = PartSharedService:AtSlot(car.Uid, slotId)
	item.Record.b = item.Record.b or Bolting.loose(FitRules.boltCount(item.Record.t))
	setSolid(item, false)
	item.Model:PivotTo(slot.Point.WorldCFrame * item.Mount:Inverse())
	local weld = Instance.new("WeldConstraint")
	weld.Name = "Fitted"
	weld.Part0 = car.Root
	weld.Part1 = item.Root
	weld.Parent = item.Root
	item.Joint = weld
	show(item)
end

local function setTurnedBy(item: Item, bolt: number, player: Player?)
	local attribute = PartSharedService:TurnAttribute(bolt)
	if player then
		item.TurnedBy[bolt] = player
		item.Model:SetAttribute(attribute, player.UserId)
	else
		item.TurnedBy[bolt] = nil
		item.Model:SetAttribute(attribute, nil)
	end
end

-- A part that is tight for the first time since it was fitted counts for
-- everyone who helped (file 01, section 5.4). In this test the same part
-- counts again every time, without the hour in between.
local function countFit(item: Item)
	local helpers = item.Helpers
	if helpers == nil or Bolting.score(item.Record.b or "") < 1 then
		return
	end
	item.Helpers = nil
	local attribute = PartSharedService:FitsAttribute(item.Record.t)
	for player in helpers do
		player:SetAttribute(attribute, PartSharedService:FitsOf(player, item.Record.t) + 1)
	end
end

local function onMoved(job: Bolting.Job, step: number)
	local item: Item? = items[job.Uid]
	if item and item.Record.b then
		item.Record.b = Bolting.withStep(item.Record.b, job.Bolt, step)
		show(item)
		local turner: Player? = item.TurnedBy[job.Bolt]
		if turner and item.Helpers then
			item.Helpers[turner] = true
		end
		countFit(item)
	end
end

local function onEnded(job: Bolting.Job, queue: Bolting.Queue)
	for _, other in queue do
		if other.Uid == job.Uid and other.Bolt == job.Bolt then
			return
		end
	end
	local item: Item? = items[job.Uid]
	if item then
		setTurnedBy(item, job.Bolt, nil)
	end
end

-- Takes a player's hands off every bolt, at the last step that is done.
local function stopTurning(player: Player)
	local queue: Bolting.Queue? = queues[player]
	if queue == nil then
		return
	end
	while queue[1] do
		local job = table.remove(queue, 1) :: Bolting.Job
		onEnded(job, queue)
	end
end

-- The part in a slot, when it is there and the player is near it.
local function findFitted(player: Player, carUid: string, slotId: string): (Car?, Slot?, Item?)
	local car: Car? = cars[carUid]
	local slot = if car then car.Slots[slotId] else nil
	if car == nil or slot == nil or slot.Item == nil then
		return nil, nil, nil
	end
	if not reaches(player, slot.Point.WorldPosition) then
		return nil, nil, nil
	end
	return car, slot, slot.Item
end

-- The nearest car whose slot of this kind is in reach. FitPart names no car,
-- and two cars may stand side by side.
local function findSlotNear(player: Player, slotId: string): (Car?, Slot?)
	local root = rootOf(player)
	if root == nil then
		return nil, nil
	end
	local best: Car?, bestSlot: Slot? = nil, nil
	local nearest = PartConfig.REACH
	for _, car in cars do
		local slot = car.Slots[slotId]
		if slot then
			local distance = (slot.Point.WorldPosition - root.Position).Magnitude
			if distance <= nearest then
				best, bestSlot, nearest = car, slot, distance
			end
		end
	end
	return best, bestSlot
end

-- Whether the player just fitted this part, so they may take it back.
local function canUndo(player: Player, item: Item): boolean
	local since = os.clock() - item.FittedAt
	return item.FittedBy == player and since <= PartConfig.UNDO_TIME + PartConfig.UNDO_SLACK
end

local function startTurn(
	player: Player,
	car: Car,
	slotId: string,
	item: Item,
	bolt: number,
	sign: number
)
	local queue: Bolting.Queue? = queues[player]
	local tool = PartConfig.ToolById[tools[player] or ""]
	local turner: Player? = item.TurnedBy[bolt]
	if queue == nil or tool == nil or (turner ~= nil and turner ~= player) then
		return
	end
	-- A part with others on it stays put, so its bolts only go tighter.
	if sign < 0 and #FitRules.sitsOn(slotId, car.IsFilled) > 0 then
		return
	end
	local step = Bolting.stepOf(item.Record.b or "", bolt)
	local seconds = tool.BoltSeconds * (if sign < 0 then PartConfig.LOOSEN_FACTOR else 1)
	if Bolting.push(queue, item.Record.u, bolt, step, sign, seconds, os.clock()) then
		setTurnedBy(item, bolt, player)
	end
end

local function stopTurn(player: Player, item: Item, bolt: number, steps: number)
	local queue: Bolting.Queue? = queues[player]
	local last = if queue then queue[#queue] else nil
	if last and last.Uid == item.Record.u and last.Bolt == bolt then
		Bolting.stopAfter(last.Turn, steps, os.clock())
	end
end

-- The lowest number no player here has. Clients pick each player's colour by it.
local function freeCrewNumber(): number
	local taken = {}
	for _, player in Players:GetPlayers() do
		local number = player:GetAttribute("CrewNumber")
		if number then
			taken[number] = true
		end
	end
	local number = 1
	while taken[number] do
		number += 1
	end
	return number
end

local function itemFolder(): Folder
	local current = folder
	if current then
		return current
	end
	local new = Instance.new("Folder")
	new.Name = "PartItems"
	new.Parent = workspace
	folder = new
	return new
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
			slots[child.Name] = { Point = child, Item = nil }
		end
	end
	cars[carUid] = {
		Uid = carUid,
		Root = root,
		Slots = slots,
		IsFilled = function(slotId: string): boolean
			local slot = slots[slotId]
			return (slot ~= nil and slot.Item ~= nil) or table.find(builtIn, slotId) ~= nil
		end,
	}
	model:SetAttribute("Uid", carUid)
	model:SetAttribute("BuiltIn", table.concat(builtIn, ","))
	CollectionService:AddTag(model, PartSharedService.CAR_TAG)
end

--[[
	Takes over a part: its record, and the model that stands for it. The
	model's PrimaryPart has an attachment "Mount" that goes on the slot, and
	"Bolt1", "Bolt2" and so on that look out of each bolt's head. The model
	lies where it is, or goes on the car when the record says so. Its Hold
	attribute may say how it sits in the hands.
]]
function Module:AddPart(record: Types.PartRecord, model: Model)
	local root = model.PrimaryPart
	assert(root, "a part needs a PrimaryPart with its points")
	local mount = root:FindFirstChild("Mount")
	assert(mount and mount:IsA("Attachment"), "a part needs a Mount")
	local solids = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanTouch = false
			if part.CanCollide then
				table.insert(solids, part)
			end
		end
	end
	local hold = model:GetAttribute("Hold")
	local item: Item = {
		Record = record,
		Model = model,
		Root = root,
		Mount = mount.CFrame,
		Hold = if typeof(hold) == "CFrame" then hold else HOLD,
		Home = model:GetPivot(),
		Solids = solids,
		TurnedBy = {},
		FittedAt = 0,
	}
	items[record.u] = item

	model:SetAttribute("Uid", record.u)
	model:SetAttribute("PartType", record.t)
	show(item)
	-- A client gets the whole part at once, with its bolt points.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(model, PartSharedService.ITEM_TAG)

	local carUid, slotId = PartSharedService:ReadSlot(record.at)
	local car: Car? = if carUid then cars[carUid] else nil
	local slot = if car and slotId then car.Slots[slotId] else nil
	if car and slotId and slot then
		putInSlot(item, car, slotId, slot)
	end
	model.Parent = itemFolder()
	-- The server owns a loose item from the start. If it only took over from the
	-- nearest player at the first drop, the push in setFree would get lost.
	if item.Record.at == PartSharedService.IN_WORLD then
		root:SetNetworkOwner(nil)
	end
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
		putDown(player, false)
	end)
end

--[[
	Puts down what a leaving player carries, and forgets them.
]]
function Module:RemovePlayer(player: Player)
	stopTurning(player)
	putDown(player, false)
	for _, item in items do
		if item.FittedBy == player then
			item.FittedBy = nil
		end
		if item.Helpers then
			item.Helpers[player] = nil
		end
	end
	queues[player] = nil
	tools[player] = nil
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
	local item: Item? = items[itemUid]
	if item == nil or item.Record.at ~= PartSharedService.IN_WORLD or carried[player] then
		return
	end
	local root = rootOf(player)
	if root and reaches(player, item.Root.Position) then
		putInHands(player, item, root)
	end
end

function Module:Drop(player: Player, isThrown: boolean)
	if rootOf(player) then
		putDown(player, isThrown)
	end
end

--[[
	Puts the part in the player's hands in a slot in reach, with its bolts
	loose.
]]
function Module:Fit(player: Player, partUid: string, slotId: string)
	local item: Item? = carried[player]
	if item == nil or item.Record.u ~= partUid then
		return
	end
	local car, slot = findSlotNear(player, slotId)
	if car and slot and FitRules.check(item.Record.t, slotId, car.IsFilled) == "Fits" then
		carried[player] = nil
		item.FittedBy = player
		item.FittedAt = os.clock()
		item.Helpers = {}
		putInSlot(item, car, slotId, slot)
	end
end

--[[
	Takes a part off the car, into the hands. Its bolts have to be loose,
	unless the same player only just fitted it.
]]
function Module:Remove(player: Player, carUid: string, slotId: string)
	local root = rootOf(player)
	local car, slot, item = findFitted(player, carUid, slotId)
	if root == nil or car == nil or slot == nil or item == nil or carried[player] then
		return
	end
	if #FitRules.sitsOn(slotId, car.IsFilled) > 0 then
		return
	end
	for _, turner in item.TurnedBy do
		if turner ~= player then
			return
		end
	end
	if Bolting.score(item.Record.b or "") > 0 and not canUndo(player, item) then
		return
	end
	stopTurning(player)
	slot.Item = nil
	item.FittedBy = nil
	putInHands(player, item, root)
end

--[[
	Starts or ends a turn of one bolt. mode is one of PartSharedService's.
]]
function Module:Bolt(player: Player, carUid: string, slotId: string, bolt: number, mode: string)
	local car, _, item = findFitted(player, carUid, slotId)
	if car == nil or item == nil or bolt > #(item.Record.b or "") then
		return
	end
	local steps = PartSharedService:ReadStop(mode)
	if steps then
		stopTurn(player, item, bolt, steps)
	elseif mode == PartSharedService.TIGHTEN then
		startTurn(player, car, slotId, item, bolt, 1)
	elseif mode == PartSharedService.LOOSEN then
		startTurn(player, car, slotId, item, bolt, -1)
	end
end

--[[
	Counts the bolt steps everyone has done by now. A player who is no longer
	near their bolt stops.
]]
function Module:CountSteps()
	local now = os.clock()
	for player, queue in queues do
		local job: Bolting.Job? = queue[1]
		if job then
			local item: Item? = items[job.Uid]
			if item and reaches(player, item.Root.Position) then
				Bolting.run(queue, now, onMoved, onEnded)
			else
				stopTurning(player)
			end
		end
	end
end

--[[
	Puts every part that fell off the world, or is too far away, back where it
	started.
]]
function Module:BringBackLost()
	-- Before the ground far below takes the player, and what they carry.
	for player, item in carried do
		if item.Root.Position.Y < item.Home.Position.Y - LOST_DEPTH then
			putDown(player, false)
		end
	end
	for _, item in items do
		if item.Record.at == PartSharedService.IN_WORLD then
			local away = item.Root.Position - item.Home.Position
			if away.Y < -LOST_DEPTH or away.Magnitude > LOST_DISTANCE then
				item.Model:PivotTo(item.Home)
				setFree(item, Vector3.zero)
			end
		end
	end
end

function Module:Init()
	NetServerService:On("PickUp", function(player: Player, itemUid: string)
		self:PickUp(player, itemUid)
	end)
	NetServerService:On("Drop", function(player: Player, isThrown: boolean)
		self:Drop(player, isThrown)
	end)
	NetServerService:On("FitPart", function(player: Player, partUid: string, slotId: string)
		self:Fit(player, partUid, slotId)
	end)
	NetServerService:On("RemovePart", function(player: Player, carUid: string, slotId: string)
		self:Remove(player, carUid, slotId)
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
	SchedulerSharedService:Every("PartBolts", BOLT_HZ, function()
		self:CountSteps()
	end)
	SchedulerSharedService:Every("PartLost", 1, function()
		self:BringBackLost()
	end)
end

return Module
