--!strict

const CollectionService = game:GetService("CollectionService")

const Item = require("./_Item")
const ItemSharedService = require("../ItemSharedService")
const Lying = require("./_Lying")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")

--[[
	The vehicles that carry things, and what lies on each of their cargo places.
	What is loaded is held fast and weighs nothing, so the vehicle drives as if
	it were empty.
]]
local Module = {}

-- Studs behind the last cargo place, where the vehicle has ended
const BEHIND = 5

type Vehicle = {
	Root: BasePart,
	Points: { Attachment },
	Items: { [number]: Item.Item? },
}

const vehicles: { [string]: Vehicle? } = {}

local function readPlace(at: string): (Vehicle?, number?)
	local place = Places.read(at)
	if place == nil or place.Kind ~= "cargo" or place.Holder == nil then
		return nil, nil
	end
	local vehicle, number = vehicles[place.Holder], tonumber(place.Spot)
	if vehicle and number and vehicle.Points[number] and vehicle.Root:IsDescendantOf(workspace) then
		return vehicle, number
	end
	return nil, nil
end

-- A thing is on the vehicle and not on the ground, so no wheel and no search
-- for the ground may hit it.
local function setSeen(item: Item.Item, isSeen: boolean)
	for _, piece in item.Model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.CanQuery = isSeen
		end
	end
end

function Module.add(vehicleId: string, model: Model)
	local root = model.PrimaryPart
	assert(root, "a vehicle needs a PrimaryPart with its cargo places")
	vehicles[vehicleId] = {
		Root = root,
		Points = ItemSharedService:CargoPoints(root),
		Items = {},
	}
	model:SetAttribute("Uid", vehicleId)
	CollectionService:AddTag(model, ItemSharedService.CargoTag)
end

-- Where a cargo place is, or nil when it is full or its vehicle isn't here.
function Module.freePoint(at: string): Attachment?
	local vehicle, number = readPlace(at)
	if vehicle and number and vehicle.Items[number] == nil then
		return vehicle.Points[number]
	end
	return nil
end

function Module.put(item: Item.Item, at: string)
	local vehicle, number = readPlace(at)
	assert(vehicle and number and vehicle.Items[number] == nil, `nothing can go to {at}`)
	vehicle.Items[number] = item
	item.Record.at = at
	item.Record.b = nil
	local lying = CFrame.new(0, Lying.heightOf(item.Model), 0) * Lying.turnOf(item.Model)
	item:HoldFast(vehicle.Root, vehicle.Points[number].CFrame * lying)
	setSeen(item, false)
	item:Show()
end

-- The cargo places of the vehicle that this place is on, or none when it isn't
-- here.
function Module.pointsAt(at: string): { Attachment }
	local vehicle = readPlace(at)
	return if vehicle then vehicle.Points else {}
end

-- A place on the ground behind the vehicle, for what can't stay on it.
function Module.behind(at: string): Vector3?
	local vehicle = readPlace(at)
	if vehicle == nil then
		return nil
	end
	local last = vehicle.Points[#vehicle.Points].CFrame.Position
	return vehicle.Root.CFrame:PointToWorldSpace(Vector3.new(0, last.Y, last.Z + BEHIND))
end

-- Makes the place of a thing free again, also on a vehicle that is gone.
-- Whoever calls it says where the thing goes.
function Module.takeOut(item: Item.Item)
	for _, vehicle in vehicles do
		if vehicle == nil then
			continue
		end
		for number, other in vehicle.Items do
			if other == item then
				vehicle.Items[number] = nil
				setSeen(item, true)
			end
		end
	end
end

-- Forgets every vehicle that is gone, and the one with this id, and gives what
-- was on them.
function Module.clearGone(replacedId: string?): { Item.Item }
	local left: { Item.Item } = {}
	for vehicleId, vehicle in vehicles do
		if vehicle == nil then
			continue
		end
		if vehicleId == replacedId or not vehicle.Root:IsDescendantOf(workspace) then
			vehicles[vehicleId] = nil
			for _, item in vehicle.Items do
				if item then
					setSeen(item, true)
					table.insert(left, item)
				end
			end
		end
	end
	return left
end

return Module
