--!strict

const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const UseLooks =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseLooks")

const ItemSharedService = require("../ItemSharedService")
const ItemWorld = require("../ItemWorld")

--[[
	What a player on foot can do with the things right here: pick one up, take
	one out of a van, open a box, or load the one in their hands. It only finds that out, and
	does none of it.
]]
local Module = {}

export type Kind =
	"PickUp"
	| "Take" -- out of a cargo place
	| "Store" -- in a cargo place
	| "Full" -- no cargo place is free
	| "Open" -- the list of what is in a box
	| "Empty" -- nothing is in the box

export type Offer = {
	Kind: Kind,
	Key: string, -- stays the same while it is about the same thing
	Uid: string, -- of the thing, or "" for a box
	At: string, -- the cargo place or the box, or "" for a loose thing
	Place: BasePart | Attachment,
	Text: string,
	-- A few more words in small
	Note: string?,
	Look: UseLooks.Look,
}

local function nameOf(thing: ItemWorld.Thing): string
	local name = string.lower(ItemSharedService:NameOf(thing.Type))
	return if thing.IsBroken then `broken {name}` else name
end

local function isInReach(position: Vector3, from: Vector3): boolean
	return (position - from).Magnitude <= ItemSharedService.OfferReach
end

-- Whether somebody here stands at the open end of the cargo bay, and not at a
-- wall beside it.
local function isBehind(vehicle: ItemWorld.Vehicle, from: Vector3): boolean
	if #vehicle.Points == 0 then
		return false
	end
	local last = vehicle.Points[#vehicle.Points].CFrame.Position
	return vehicle.Root.CFrame:PointToObjectSpace(from).Z > last.Z
end

local function vehicleOf(at: string, vehicles: { ItemWorld.Vehicle }): ItemWorld.Vehicle?
	local place = Places.read(at)
	if place and place.Kind == "cargo" then
		for _, vehicle in vehicles do
			if vehicle.Uid == place.Holder then
				return vehicle
			end
		end
	end
	return nil
end

-- The cargo place nearest to somebody who can load a vehicle from here, or nil.
local function nearestPlace(vehicle: ItemWorld.Vehicle, from: Vector3): Attachment?
	local nearest: Attachment? = nil
	local least = ItemSharedService.OfferCargoReach
	if isBehind(vehicle, from) then
		for _, point in vehicle.Points do
			local distance = (point.WorldPosition - from).Magnitude
			if distance <= least then
				nearest, least = point, distance
			end
		end
	end
	return nearest
end

--[[
	What a player with empty hands can do.
]]
function Module.onFoot(
	things: { ItemWorld.Thing },
	vehicles: { ItemWorld.Vehicle },
	from: Vector3
): { Offer }
	local offers: { Offer } = {}
	for _, thing in things do
		local vehicle = vehicleOf(thing.At, vehicles)
		if thing.At == ItemSharedService.InWorld and isInReach(thing.Root.Position, from) then
			table.insert(offers, {
				Kind = "PickUp",
				Key = `{thing.Uid}:PickUp`,
				Uid = thing.Uid,
				At = "",
				Place = thing.Root,
				Text = `Pick up {nameOf(thing)}`,
				Note = thing.Note,
				Look = "Action",
			})
		elseif vehicle and nearestPlace(vehicle, from) then
			table.insert(offers, {
				Kind = "Take",
				Key = `{thing.Uid}:Take`,
				Uid = thing.Uid,
				At = thing.At,
				Place = thing.Root,
				Text = `Take out {nameOf(thing)}`,
				Note = thing.Note,
				Look = "Action",
			})
		end
	end
	return offers
end

--[[
	What a player with empty hands can do with the boxes.
]]
function Module.atBoxes(boxes: { ItemWorld.Box }, from: Vector3): { Offer }
	local offers: { Offer } = {}
	for _, box in boxes do
		if not isInReach(box.Root.Position, from) then
			continue
		end
		local isEmpty = #box.Inside == 0
		table.insert(
			offers,
			{
				Kind = if isEmpty then "Empty" else "Open",
				Key = `{box.Id}:Open`,
				Uid = "",
				At = Places.inBox(box.Id),
				Place = box.Root,
				Text = if isEmpty then "Nothing left in here" else "Open box",
				Look = if isEmpty then "Refused" else "Action",
			} :: Offer
		)
	end
	return offers
end

--[[
	The vehicle whose cargo a player can reach from here.
]]
function Module.open(vehicles: { ItemWorld.Vehicle }, from: Vector3): ItemWorld.Vehicle?
	for _, vehicle in vehicles do
		if nearestPlace(vehicle, from) then
			return vehicle
		end
	end
	return nil
end

-- What a player can do at one vehicle with the thing in their hands. It goes
-- to the first free place, which is the furthest from the door, and the
-- button is at the nearest one.
local function loading(
	thing: ItemWorld.Thing,
	vehicle: ItemWorld.Vehicle,
	button: Attachment,
	isFull: { [string]: boolean? }
): Offer
	for number in vehicle.Points do
		local at = Places.inCargo(vehicle.Uid, number)
		if not isFull[at] then
			return {
				Kind = "Store",
				Key = `{vehicle.Uid}:Store`,
				Uid = thing.Uid,
				At = at,
				Place = button,
				Text = `Load {nameOf(thing)}`,
				Note = thing.Note,
				Look = "Action",
			}
		end
	end
	return {
		Kind = "Full",
		Key = `{vehicle.Uid}:Full`,
		Uid = thing.Uid,
		At = "",
		Place = button,
		Text = "No room left in here",
		Look = "Refused",
	}
end

--[[
	What a player can do with the thing in their hands.
]]
function Module.carrying(
	thing: ItemWorld.Thing,
	things: { ItemWorld.Thing },
	vehicles: { ItemWorld.Vehicle },
	from: Vector3
): { Offer }
	local isFull: { [string]: boolean? } = {}
	for _, other in things do
		isFull[other.At] = true
	end
	local offers: { Offer } = {}
	for _, vehicle in vehicles do
		local button = nearestPlace(vehicle, from)
		if button then
			table.insert(offers, loading(thing, vehicle, button, isFull))
		end
	end
	return offers
end

return Module
