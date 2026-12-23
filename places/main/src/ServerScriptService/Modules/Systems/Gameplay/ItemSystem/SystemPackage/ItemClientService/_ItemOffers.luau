--!strict

const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const UseLooks =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseLooks")

const ItemSharedService = require("../ItemSharedService")
const ItemWorld = require("../ItemWorld")

--[[
	What a player on foot can do with the things right here: pick one up, take
	one out of a van, or load the one in their hands. It only finds that out, and
	does none of it.
]]
local Module = {}

export type Kind =
	"PickUp"
	| "Take" -- out of a cargo place
	| "Store" -- in a cargo place
	| "Full" -- no cargo place is free

export type Offer = {
	Kind: Kind,
	Key: string, -- stays the same while it is about the same thing
	Uid: string, -- of the thing
	At: string, -- the cargo place, or "" for a loose thing
	Place: BasePart | Attachment,
	Text: string,
	Look: UseLooks.Look,
}

local function nameOf(thing: ItemWorld.Thing): string
	return string.lower(ItemSharedService:NameOf(thing.Type))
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
		if not isInReach(thing.Root.Position, from) then
			continue
		end
		local vehicle = vehicleOf(thing.At, vehicles)
		if thing.At == ItemSharedService.InWorld then
			table.insert(offers, {
				Kind = "PickUp",
				Key = `{thing.Uid}:PickUp`,
				Uid = thing.Uid,
				At = "",
				Place = thing.Root,
				Text = `Pick up {nameOf(thing)}`,
				Look = "Action",
			})
		elseif vehicle and isBehind(vehicle, from) then
			table.insert(offers, {
				Kind = "Take",
				Key = `{thing.Uid}:Take`,
				Uid = thing.Uid,
				At = thing.At,
				Place = thing.Root,
				Text = `Take out {nameOf(thing)}`,
				Look = "Action",
			})
		end
	end
	return offers
end

--[[
	What a player can do with the thing in their hands at one vehicle: load it in
	the first free place, which is the furthest from the door.
]]
local function loading(
	thing: ItemWorld.Thing,
	vehicle: ItemWorld.Vehicle,
	isFull: { [string]: boolean? },
	from: Vector3
): Offer?
	local nearest: Attachment? = nil
	for number, point in vehicle.Points do
		if not isInReach(point.WorldPosition, from) then
			continue
		end
		nearest = point
		local at = Places.inCargo(vehicle.Uid, number)
		if not isFull[at] then
			return {
				Kind = "Store",
				Key = `{vehicle.Uid}:Store`,
				Uid = thing.Uid,
				At = at,
				Place = point,
				Text = `Load {nameOf(thing)}`,
				Look = "Action",
			}
		end
	end
	return if nearest
		then {
			Kind = "Full",
			Key = `{vehicle.Uid}:Full`,
			Uid = thing.Uid,
			At = "",
			Place = nearest,
			Text = "No room left in here",
			Look = "Refused",
		}
		else nil
end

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
		local offer = if isBehind(vehicle, from) then loading(thing, vehicle, isFull, from) else nil
		if offer then
			table.insert(offers, offer)
		end
	end
	return offers
end

return Module
