--!strict

const Players = game:GetService("Players")

const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const PartsDrawer =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/PartsDrawer")
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

const Boxes = require("@self/_Boxes")
const Cargo = require("@self/_Cargo")
const Item = require("@self/_Item")
const ItemSharedService = require("./ItemSharedService")
const PartShapes = require("./PartShapes")
const PlayerBody = require("./PlayerBody")

type Record = Types.PartRecord

export type NewThing = {
	-- A part type id from Data/Parts, such as "battery_std"
	Type: string,
	-- Where its middle goes in the world, or a place from Shared/Places, such
	-- as Places.onCar(kettuId, "wheel_fl").
	At: CFrame | string,
	-- 100 without a word
	Condition: number?,
	Quality: number?,
	-- For one that is fitted: a digit from 0 to 8 for each bolt. Loose without
	-- a word.
	Bolts: string?,
	-- Extra values from Data/PartValues
	Values: { [string]: number }?,
}

-- A thing this close to a turned place of its yard was in it, in studs.
const SAME_PLACE = 1

-- A farm's yard, where it is on this server. What lies in it moves along when
-- the farm loads on another plot.
export type Yard = {
	Middle: CFrame,
	-- Studs along the X and the Z of Middle
	Size: Vector2,
	-- Where a thing goes that somebody holds when the farm is saved or its
	-- carrier leaves. The middle without a word.
	Return: Vector3?,
	-- Places where a thing stands turned, such as a wheel against a wall. A save
	-- only knows where it was, and one of this type that was here stands so again.
	Turned: { TurnedPlace }?,
}

export type TurnedPlace = { Type: string, At: CFrame }

export type Item = Item.Item
export type Box = Boxes.Box

-- Who fits things on cars. The part system knows their slots and bolts.
export type Fitter = {
	-- Whether the slot in this place is on a car here and empty.
	HasRoomAt: (at: string) -> boolean,
	-- Puts a thing in the slot that its record names.
	Fit: (item: Item.Item) -> (),
	-- Empties the slot of a thing that goes away.
	TakeOff: (item: Item.Item) -> (),
}

type Thing = {
	-- It is the one of the Item while the thing is in the world.
	Record: Record,
	-- False for one that nobody can see now, such as in a box, or a part of a
	-- car that isn't there. Its record waits.
	HasBody: boolean,
}

type Farm = {
	Yard: Yard?,
	Things: { Thing },
}

--[[
	Every thing that a player can carry: where it is, and who has it in their
	hands. It puts things into the world and takes them out again. A thing
	belongs to the farm in its id, or to none, such as on a test ground.

	The farm's drawer "parts" gets the whole list whenever the farm is saved,
	and FarmClosed takes the things away, so callers need neither.

	Devices only ask, through the remotes in Init, and see the answer in the
	attributes that ItemSharedService describes. Everything is checked here
	again, and a request that is not possible is dropped without an answer.
]]
local Module = {
	-- A thing has a new place: its id, the at of its record, and the player who
	-- did it, or nil.
	Moved = Signal.new() :: Signal.Signal<string, string, Player?>,
}

-- Times a second the server looks for a player who died with something in their
-- hands.
const UPDATE_HZ = 5

-- In this order a box shows its things.
const STATES: { ItemSharedService.State } = { "good", "worn", "broken" }

-- The game supplies it, so this package knows no part's looks.
local buildModel: ((partType: string, slotId: string?) -> Model)? = nil
local fitter: Fitter? = nil

const items: { [string]: Item.Item? } = {}
const carried: { [Player]: Item.Item? } = {}
local folder: Folder? = nil

local farms: { [string]: Farm? } = {}

local function farmOf(farmId: string): Farm
	local current = farms[farmId]
	if current then
		return current
	end
	local new: Farm = { Yard = nil, Things = {} }
	farms[farmId] = new
	return new
end

local function toNumbers(position: Vector3): { number }
	return { position.X, position.Y, position.Z }
end

-- The at and the p of a thing that lies here.
local function describe(farm: Farm, position: Vector3): (string, { number })
	local yard = farm.Yard
	if yard then
		local inside = yard.Middle:PointToObjectSpace(position)
		if math.abs(inside.X) <= yard.Size.X / 2 and math.abs(inside.Z) <= yard.Size.Y / 2 then
			return "world", toNumbers(inside)
		end
	end
	return "ground", toNumbers(position)
end

-- Where a record says that a thing lies, or nil when that can't be told.
local function readPosition(farm: Farm, record: Record): Vector3?
	local numbers = record.p
	if numbers == nil or not Places.needsPosition(record.at) then
		return nil
	end
	local position = Vector3.new(numbers[1], numbers[2], numbers[3])
	if record.at == "ground" then
		return position
	end
	return if farm.Yard then farm.Yard.Middle:PointToWorldSpace(position) else nil
end

-- The turned place of the yard that a thing was in, if it was in one.
local function findTurned(farm: Farm, partType: string, position: Vector3): CFrame?
	local places: { TurnedPlace } = (farm.Yard and farm.Yard.Turned) or {}
	for _, place in places do
		if place.Type == partType and (place.At.Position - position).Magnitude < SAME_PLACE then
			return place.At
		end
	end
	return nil
end

local function newModel(partType: string, slotId: string?): Model
	assert(buildModel, "ItemServerService:SetModels comes before the first thing")
	return buildModel(partType, slotId)
end

local function itemFolder(): Folder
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

local function adopt(record: Record, model: Model): Item.Item
	local item = Item.new(record, model, itemFolder())
	items[record.u] = item
	return item
end

-- Puts the thing of a record into the world, and answers whether it could.
local function show(farm: Farm, record: Record): boolean
	local place = Places.read(record.at)
	if place and (place.Kind == "car" or place.Kind == "stand") then
		if fitter == nil or not fitter.HasRoomAt(record.at) then
			return false
		end
		local fitted = adopt(record, newModel(record.t))
		fitter.Fit(fitted)
		fitted:SetHome()
		return true
	elseif place and place.Kind == "cargo" then
		if Cargo.freePoint(record.at) == nil then
			return false
		end
		local loaded = adopt(record, newModel(record.t))
		Cargo.put(loaded, record.at)
		loaded:SetHome()
		return true
	end
	local position = readPosition(farm, record)
	if position == nil then
		return false
	end
	record.p = nil
	local item = adopt(record, newModel(record.t))
	local turned = findTurned(farm, record.t, position)
	if turned then
		item:StandAt(turned)
	else
		item:LayAt(position)
	end
	return true
end

-- Tries again to show what had nowhere to go.
local function showWaiting(farm: Farm)
	for _, thing in farm.Things do
		if not thing.HasBody then
			thing.HasBody = show(farm, thing.Record)
		end
	end
end

-- The farm that a thing, a car or a box belongs to by its id, if it is here.
local function farmOfId(id: string): Farm?
	local farmId = ThingId.farmOf(id)
	return if farmId then farms[farmId] else nil
end

-- Tells the devices what is in a box, the good things first.
local function showBox(boxId: string)
	local farm = farmOfId(boxId)
	local inside: { ItemSharedService.Inside } = {}
	if farm then
		const at = Places.inBox(boxId)
		for _, state in STATES do
			for _, thing in farm.Things do
				local record = thing.Record
				if record.at == at and ItemSharedService:StateOf(record.c) == state then
					table.insert(inside, { Uid = record.u, Type = record.t, State = state })
				end
			end
		end
	end
	Boxes.show(boxId, inside)
end

-- Does the same for the box in a place, if it is one.
local function showBoxAt(at: string)
	local place = Places.read(at)
	if place and place.Kind == "box" and place.Holder then
		showBox(place.Holder)
	end
end

-- Changes what a player has in their hands. A heavy thing makes them slower.
local function setCarried(player: Player, item: Item.Item?)
	carried[player] = item
	if item then
		local partType = Parts.Types[item.Record.t]
		UseServerService:SetHands(player, if partType then partType.Mass else 0)
	else
		UseServerService:SetHands(player, nil)
	end
end

local function carrierOf(item: Item.Item): Player?
	for player, held in carried do
		if held == item then
			return player
		end
	end
	return nil
end

-- Where a thing goes that is in somebody's hands when its farm is saved, or
-- when they leave. nil for one without a yard here.
local function returnPlace(item: Item.Item): Vector3?
	local farmId = ThingId.farmOf(item.Record.u)
	local farm = if farmId then farms[farmId] else nil
	local yard = if farm then farm.Yard else nil
	return if yard then yard.Return or yard.Middle.Position else nil
end

local function putDown(player: Player)
	local item = carried[player]
	if item then
		setCarried(player, nil)
		item:PutDown(PlayerBody.living(player))
		Module.Moved:Fire(item.Record.u, item.Record.at, player)
	end
end

local function isFitted(item: Item.Item): boolean
	local place = Places.read(item.Record.at)
	return place ~= nil and (place.Kind == "car" or place.Kind == "stand")
end

-- Takes a thing out of its slot or its cargo place.
local function leaveHolder(item: Item.Item)
	if fitter and isFitted(item) then
		fitter.TakeOff(item)
	end
	Cargo.takeOut(item)
end

-- Makes a thing again whose model Roblox destroyed. A hacked device can take
-- one that deep out of the world before BringBackLost sees it.
local function makeAgain(item: Item.Item)
	local player = carrierOf(item)
	if player then
		setCarried(player, nil)
	end
	leaveHolder(item)
	item.Model:Destroy()
	local record = item.Record
	record.at = ItemSharedService.InWorld
	record.b = nil
	local new = adopt(record, item.Spare)
	new.Rest = item.Rest
	new.Home = item.Home
	new:GoBack()
end

local function takeOutOfWorld(uid: string)
	local item = items[uid]
	if item == nil then
		return
	end
	local player = carrierOf(item)
	if player then
		setCarried(player, nil)
	end
	leaveHolder(item)
	items[uid] = nil
	item:Destroy()
end

-- Lays down what was on vehicles that are gone. The one with this id gets a
-- new model.
local function layDownLeft(replacedId: string?)
	for _, item in Cargo.clearGone(replacedId) do
		if not item:IsDestroyed() then
			item:LayAt(item.Rest.Position)
		end
	end
end

-- Whether a place is on a vehicle or a stand of this farm.
local function isOf(farmId: string, place: Places.Place?): boolean
	return place ~= nil and place.Holder ~= nil and ThingId.farmOf(place.Holder) == farmId
end

-- The record of a thing as a save can keep it, in a copy.
local function toSaved(farmId: string, farm: Farm, thing: Thing): Record
	local record = deepCopy(thing.Record)
	local item = if thing.HasBody then items[record.u] else nil
	local place = Places.read(record.at)
	local kind = if place then place.Kind else "world"
	const isFastened = kind == "car" or kind == "stand" or kind == "cargo"
	if item == nil or (isFastened and isOf(farmId, place)) then
		return record
	end
	local spot = if item:IsDestroyed() or item:HasFallen()
		then item.Rest.Position
		else item.Model:GetPivot().Position
	-- A car, a stand or a van that isn't the farm's own may never come back. A part
	-- that is on one goes home, and cargo counts as lying behind the van.
	if kind == "hands" or kind == "car" or kind == "stand" then
		spot = returnPlace(item) or spot
	elseif kind == "cargo" then
		spot = Cargo.behind(record.at) or spot
	end
	record.at, record.p = describe(farm, spot)
	record.b = nil
	return record
end

local function listOf(farmId: string): { Record }
	local list: { Record } = {}
	local farm = farms[farmId]
	if farm then
		for _, thing in farm.Things do
			table.insert(list, toSaved(farmId, farm, thing))
		end
	end
	return list
end

local function idsOf(farm: Farm): { [string]: boolean? }
	local ids: { [string]: boolean? } = {}
	for _, thing in farm.Things do
		ids[thing.Record.u] = true
	end
	return ids
end

-- Records in the drawer that PutBack hasn't seen yet stay in it.
local function writeDrawer(farmId: string)
	local drawer: { Record }? = SaveServerService:FarmDrawer(farmId, PartsDrawer)
	local farm = farms[farmId]
	if drawer == nil or farm == nil then
		return
	end
	local ids = idsOf(farm)
	local list = listOf(farmId)
	for _, record in drawer do
		if not ids[record.u] then
			table.insert(list, record)
		end
	end
	table.clear(drawer)
	table.move(list, 1, #list, 1, drawer)
end

--[[
	Sets who makes the model of a part type, for a slot or to lie around. It has
	the points that PartServerService:AddPart asks for. Its attribute Hold may say
	how it sits in the hands, and Lies how it is turned when it lies on the ground.
]]
function Module:SetModels(build: (partType: string, slotId: string?) -> Model)
	buildModel = build
end

--[[
	Gives a thing the look that belongs in this slot, if it has another one now.
	A door for the left side is no door for the right.
]]
function Module:ShapeFor(item: Item.Item, slotId: string)
	local name = PartShapes.nameOf(item.Record.t, slotId)
	if item.Model.Name ~= name and PartShapes.has(name) then
		item:Become(newModel(item.Record.t, slotId))
	end
end

function Module:SetFitter(newFitter: Fitter)
	fitter = newFitter
end

--[[
	Takes a model over that already stands for a record, and gives the Item. One
	that is loose lies where the model is. The caller fits one that goes on a
	car.
]]
function Module:Adopt(record: Record, model: Model): Item.Item
	local item = adopt(record, model)
	if record.at == ItemSharedService.InWorld then
		-- The server owns a loose thing from the start. If it only took over from
		-- the nearest player at the first drop, the push that makes it fall
		-- would get lost.
		item:GoBack()
	end
	return item
end

--[[
	Puts a new thing of a farm into the world, and answers with its id. The farm
	has to be open.

		ItemServerService:Add(farmId, { Type = "battery_std", At = counter.WorldCFrame })
]]
function Module:Add(farmId: string, thing: NewThing): string
	local farm = farmOf(farmId)
	local record: Record = {
		u = SaveServerService:NewId(farmId),
		t = thing.Type,
		at = "world",
		b = thing.Bolts,
		c = thing.Condition or 100,
		q = thing.Quality,
		x = thing.Values,
	}
	local at = thing.At
	if typeof(at) == "string" then
		assert(
			Places.canBeSaved(at) and not Places.needsPosition(at),
			`a new thing can't be at "{at}"`
		)
		record.at = at
		table.insert(farm.Things, { Record = record, HasBody = show(farm, record) })
		showBoxAt(at)
	else
		local model = newModel(thing.Type)
		model:PivotTo(at)
		self:Adopt(record, model)
		table.insert(farm.Things, { Record = record, HasBody = true })
	end
	return record.u
end

--[[
	Where every thing of a farm is now, as the records of its save. They are
	copies, so changing one changes nothing.

		for _, record in ItemServerService:List(farmId) do
			print(record.t, record.at, record.p)
		end
]]
function Module:List(farmId: string): { Record }
	return listOf(farmId)
end

--[[
	Puts everything into the world that the farm's drawer "parts" holds, and
	answers how many things the farm has then. Its cars come first, or their
	parts have nowhere to go. Things that are there already stay as they are.

	yard says where the farm's yard is now. Without it nothing can go back there.

		ItemServerService:PutBack(farmId, { Middle = middle, Size = plot.Yard })
]]
function Module:PutBack(farmId: string, yard: Yard?): number
	local drawer: { Record }? = SaveServerService:FarmDrawer(farmId, PartsDrawer)
	assert(drawer, `the farm {farmId} is not open`)
	local farm = farmOf(farmId)
	farm.Yard = yard or farm.Yard
	showWaiting(farm)
	local ids = idsOf(farm)
	for _, saved in drawer do
		if not ids[saved.u] then
			local record = deepCopy(saved)
			table.insert(farm.Things, { Record = record, HasBody = show(farm, record) })
			showBoxAt(record.at)
		end
	end
	return #farm.Things
end

--[[
	Takes everything of a farm out of the world, also out of hands, off its cars
	and out of vans. While the farm is open its drawer gets the list first, so
	PutBack brings it all again. When the farm closes, this happens by itself.

		ItemServerService:TakeAway(farmId)
]]
function Module:TakeAway(farmId: string)
	local farm = farms[farmId]
	if farm == nil then
		return
	end
	writeDrawer(farmId)
	farms[farmId] = nil
	for _, thing in farm.Things do
		takeOutOfWorld(thing.Record.u)
	end
end

--[[
	Takes one thing out of the world and out of its farm's save for good.
]]
function Module:Remove(uid: string)
	takeOutOfWorld(uid)
	local farmId = ThingId.farmOf(uid)
	if farmId == nil then
		return
	end
	local farm = farms[farmId]
	if farm then
		for index, thing in farm.Things do
			if thing.Record.u == uid then
				table.remove(farm.Things, index)
				showBoxAt(thing.Record.at)
				break
			end
		end
	end
	local drawer: { Record }? = SaveServerService:FarmDrawer(farmId, PartsDrawer)
	if drawer then
		for index, record in drawer do
			if record.u == uid then
				table.remove(drawer, index)
				break
			end
		end
	end
end

--[[
	Where a thing is in the world, or nil for one that nobody can see.
]]
function Module:Find(uid: string): CFrame?
	local item = items[uid]
	if item == nil then
		return nil
	end
	return if item:IsDestroyed() then item.Rest else item.Model:GetPivot()
end

--[[
	What the save would hold about a thing, in a copy, or nil when there is none.
]]
function Module:Read(uid: string): Record?
	local item = items[uid]
	if item then
		return deepCopy(item.Record)
	end
	local farm = farmOfId(uid)
	if farm then
		for _, thing in farm.Things do
			if thing.Record.u == uid then
				return deepCopy(thing.Record)
			end
		end
	end
	return nil
end

--[[
	Makes a box of a part in the world. Players can take out what the farm has in
	the place box:<Id>. It is over when the part goes.

		ItemServerService:AddBox({ Id = `{farmId}.motor`, At = crate, Title = "MOTOR" })
]]
function Module:AddBox(box: Box)
	Boxes.add(box)
	showBox(box.Id)
end

--[[
	Takes a vehicle into use whose PrimaryPart has cargo places: attachments
	named cargo_1, cargo_2 and so on. Things that a save has on it come with it.
	When it leaves the world, what is on it lies where it was last.
]]
function Module:AddCargo(vehicleId: string, model: Model)
	layDownLeft(vehicleId)
	Cargo.add(vehicleId, model)
	self:ShowWaiting()
end

--[[
	Shows the things that waited for a car or a van, now that one is here.
]]
function Module:ShowWaiting()
	for _, farm in farms do
		if farm then
			showWaiting(farm)
		end
	end
end

--[[
	Tells what becomes of a part whose car is gone. One of the car's own farm
	waits for the car to come back, and any other lies where the car was.
]]
function Module:LoseCar(item: Item.Item)
	local uid, place = item.Record.u, Places.read(item.Record.at)
	local farmId = ThingId.farmOf(uid)
	local farm = if farmId then farms[farmId] else nil
	if farmId and farm and isOf(farmId, place) then
		for _, thing in farm.Things do
			if thing.Record.u == uid then
				thing.HasBody = false
			end
		end
		items[uid] = nil
		item:Destroy()
	elseif item:IsDestroyed() then
		makeAgain(item)
	else
		item:LayAt(item.Rest.Position)
	end
end

--[[
	What a player has in their hands.
]]
function Module:GetCarried(player: Player): Item.Item?
	return carried[player]
end

--[[
	Empties a player's hands without putting the thing down. The caller takes it.
]]
function Module:TakeFromHands(player: Player): Item.Item?
	local item = carried[player]
	if item then
		setCarried(player, nil)
	end
	return item
end

--[[
	Puts a thing in the empty hands of a player.
]]
function Module:PutInHands(player: Player, item: Item.Item)
	local body = PlayerBody.living(player)
	if body and carried[player] == nil then
		setCarried(player, item)
		item:PutInHands(player, body)
		Module.Moved:Fire(item.Record.u, item.Record.at, player)
	end
end

local function mayTouch(player: Player, item: Item.Item): boolean
	return not item:IsDestroyed() and Permissions:May(player, "Use", ThingId.farmOf(item.Record.u))
end

--[[
	Takes a loose thing in the hands.
]]
function Module:PickUp(player: Player, uid: string)
	local item = items[uid]
	if item == nil or item.Record.at ~= ItemSharedService.InWorld or carried[player] then
		return
	end
	local isNear = PlayerBody.reaches(player, item.Root.Position, ItemSharedService.Reach)
	if isNear and mayTouch(player, item) then
		self:PutInHands(player, item)
	end
end

--[[
	Puts a loose thing in the empty hands of a player, wherever it is. The caller knows that
	it is for them, as a shop does that has just sold it.
]]
function Module:Give(player: Player, uid: string)
	local item = items[uid]
	if item and item.Record.at == ItemSharedService.InWorld then
		self:PutInHands(player, item)
	end
end

function Module:Drop(player: Player)
	if PlayerBody.living(player) then
		putDown(player)
	end
end

-- Whether a player reaches the cargo of the vehicle that this place is on.
-- Whoever reaches one place can push things to the others and pull them out.
local function reachesCargo(player: Player, at: string): boolean
	for _, point in Cargo.pointsAt(at) do
		if PlayerBody.reaches(player, point.WorldPosition, ItemSharedService.CargoReach) then
			return true
		end
	end
	return false
end

--[[
	Puts the thing in the player's hands in a cargo place in reach. at is that
	place, such as "cargo:4ldqpds.1:2".
]]
function Module:Store(player: Player, uid: string, at: string)
	local item = carried[player]
	local place = Places.read(at)
	if place == nil or not Permissions:May(player, "Use", ThingId.farmOf(place.Holder or "")) then
		return
	end
	if item == nil or item.Record.u ~= uid or item:IsDestroyed() or Cargo.freePoint(at) == nil then
		return
	end
	if reachesCargo(player, at) then
		setCarried(player, nil)
		Cargo.put(item, at)
		Module.Moved:Fire(uid, at, player)
	end
end

-- Takes a thing out of a box, into the empty hands of a player. It gets its model
-- now.
local function takeFromBox(player: Player, uid: string, at: string, boxId: string)
	local farm, box = farmOfId(boxId), Boxes.find(boxId)
	if farm == nil or box == nil then
		return
	elseif not Permissions:May(player, "Use", ThingId.farmOf(boxId)) then
		return
	elseif not PlayerBody.reaches(player, box.Position, ItemSharedService.Reach) then
		return
	end
	for _, thing in farm.Things do
		local record = thing.Record
		if record.u == uid and record.at == at and not thing.HasBody then
			local model = newModel(record.t)
			-- If it is ever lost, it comes back on top of its box.
			model:PivotTo(box.CFrame * CFrame.new(0, box.Size.Y / 2 + model:GetExtentsSize().Y, 0))
			thing.HasBody = true
			Module:PutInHands(player, adopt(record, model))
			showBox(boxId)
			return
		end
	end
end

--[[
	Takes a thing out of a cargo place or a box, into the hands.
]]
function Module:Take(player: Player, uid: string, at: string)
	local item = items[uid]
	local place = Places.read(at)
	if place and place.Kind == "box" and place.Holder then
		if carried[player] == nil and PlayerBody.living(player) then
			takeFromBox(player, uid, at, place.Holder)
		end
		return
	end
	if item == nil or item.Record.at ~= at or carried[player] then
		return
	end
	if place == nil or place.Kind ~= "cargo" then
		return
	end
	if reachesCargo(player, at) and mayTouch(player, item) then
		Cargo.takeOut(item)
		self:PutInHands(player, item)
	end
end

--[[
	Puts down what a player carries when their body goes.
]]
function Module:AddPlayer(player: Player)
	player.CharacterRemoving:Connect(function()
		putDown(player)
	end)
end

--[[
	Takes the thing out of a leaving player's hands. It goes back to its farm, so
	nobody has to look for it on the road.
]]
function Module:RemovePlayer(player: Player)
	local item = carried[player]
	local home = if item then returnPlace(item) else nil
	if item and home and not item:IsDestroyed() then
		setCarried(player, nil)
		item:LayAt(home)
		Module.Moved:Fire(item.Record.u, item.Record.at, player)
	else
		putDown(player)
	end
end

--[[
	Puts down what a dead player carries.
]]
function Module:Update()
	for player in carried do
		if PlayerBody.living(player) == nil then
			putDown(player)
		end
	end
end

--[[
	Puts every thing that fell off the world back where it was safe last: things
	are never lost (file 01, section 5.7). However far away they lie, they stay.
]]
function Module:BringBackLost()
	layDownLeft()
	for _, item in items do
		if item == nil then
			continue
		elseif item:IsDestroyed() then
			makeAgain(item)
			continue
		end
		item:NoteRest()
		if item:HasFallen() then
			-- Before the ground far below takes the player, and what they carry.
			local player = carrierOf(item)
			if player then
				putDown(player)
			end
			if item.Record.at == ItemSharedService.InWorld then
				item:GoBack()
			end
		end
	end
end

function Module:Init()
	SaveServerService.FarmSaving:Connect(writeDrawer)
	SaveServerService.FarmClosed:Connect(function(farmId: string)
		self:TakeAway(farmId)
	end)
	NetServerService:On("PickUp", function(player: Player, uid: string)
		self:PickUp(player, uid)
	end)
	-- The remote can also ask for a throw, which nobody has built yet.
	NetServerService:On("Drop", function(player: Player)
		self:Drop(player)
	end)
	NetServerService:On("Store", function(player: Player, uid: string, at: string)
		self:Store(player, uid, at)
	end)
	NetServerService:On("Take", function(player: Player, uid: string, at: string)
		self:Take(player, uid, at)
	end)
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
	SchedulerSharedService:Every("ItemUpdate", UPDATE_HZ, function()
		self:Update()
	end)
	SchedulerSharedService:Every("ItemLost", 1, function()
		self:BringBackLost()
	end)
end

return Module
