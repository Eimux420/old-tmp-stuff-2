--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const ItemWorld =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemWorld")

const FitRules = require("../FitRules")
const PartSharedService = require("../PartSharedService")

--[[
	Reads the parts and cars near the player from the models the server made.
	Nothing here changes anything.
]]
local Module = {}

export type CarPart = {
	Uid: string,
	Type: string,
	Model: Model,
	Root: BasePart,
	At: string,
	-- Set while it is on a car.
	CarUid: string?,
	SlotId: string?,
	Bolts: string,
	-- Good for nothing any more
	IsBroken: boolean,
}

export type Car = {
	Uid: string,
	-- The places on it where parts go
	Slots: { Attachment },
	IsFilled: FitRules.IsFilled,
	-- Whether the part in this slot is broken
	HasBroken: (slotId: string) -> boolean,
	-- Whether the part in this slot carries the car, so it stays on
	IsHeld: (slotId: string) -> boolean,
	-- Whether something is in the way of the bolts in this slot
	IsCovered: (slotId: string) -> boolean,
}

--[[
	The parts near this place.
]]
function Module.carParts(from: Vector3): { CarPart }
	local list: { CarPart } = {}
	for _, thing in ItemWorld.things(from) do
		local carUid, slotId = PartSharedService:ReadSlot(thing.At)
		local bolts = thing.Model:GetAttribute("Bolts")
		table.insert(list, {
			Uid = thing.Uid,
			Type = thing.Type,
			Model = thing.Model,
			Root = thing.Root,
			At = thing.At,
			CarUid = carUid,
			SlotId = slotId,
			Bolts = if typeof(bolts) == "string" then bolts else "",
			IsBroken = thing.IsBroken,
		})
	end
	return list
end

-- The slots of every car on this device, by the car's id
local function slotsByCar(): { [string]: { Attachment }? }
	local byCar: { [string]: { Attachment }? } = {}
	for _, point in CollectionService:GetTagged(PartSharedService.SlotTag) do
		local uid = point:GetAttribute("Car")
		if point:IsA("Attachment") and typeof(uid) == "string" then
			local list = byCar[uid] or {}
			table.insert(list, point)
			byCar[uid] = list
		end
	end
	return byCar
end

--[[
	The cars near this place, with these parts on them.
]]
function Module.cars(carParts: { CarPart }, from: Vector3): { Car }
	local list = {}
	local slots = slotsByCar()
	for _, model in CollectionService:GetTagged(PartSharedService.CarTag) do
		local root = ItemWorld.rootNear(model, from)
		local uid, builtIn = model:GetAttribute("Uid"), model:GetAttribute("BuiltIn")
		if root and typeof(uid) == "string" and typeof(builtIn) == "string" then
			local filled: { [string]: boolean? } = {}
			local broken: { [string]: boolean? } = {}
			for _, slotId in string.split(builtIn, ",") do
				filled[slotId] = true
			end
			for _, carPart in carParts do
				if carPart.CarUid == uid and carPart.SlotId then
					filled[carPart.SlotId] = true
					broken[carPart.SlotId] = carPart.IsBroken
				end
			end
			local held = model:GetAttribute("Held")
			local points: { Attachment } = slots[uid] or {} :: { Attachment }
			table.insert(list, {
				Uid = uid,
				Slots = points,
				IsFilled = function(slotId: string): boolean
					return filled[slotId] == true
				end,
				HasBroken = function(slotId: string): boolean
					return broken[slotId] == true
				end,
				IsHeld = function(slotId: string): boolean
					return typeof(held) == "string"
						and table.find(string.split(held, ","), slotId) ~= nil
				end,
				IsCovered = function(slotId: string): boolean
					for _, point in points do
						if point.Name == slotId then
							return point:GetAttribute("Covered") == true
						end
					end
					return false
				end,
			})
		end
	end
	return list
end

function Module.find(carParts: { CarPart }, uid: string?): CarPart?
	for _, carPart in carParts do
		if carPart.Uid == uid then
			return carPart
		end
	end
	return nil
end

--[[
	The part's bolt points, in order.
]]
function Module.boltPoints(carPart: CarPart): { Attachment }
	local points = {}
	while true do
		local point = carPart.Root:FindFirstChild(`Bolt{#points + 1}`)
		if point == nil or not point:IsA("Attachment") then
			return points
		end
		table.insert(points, point)
	end
end

--[[
	The user id of the player who turns a bolt, if someone does.
]]
function Module.turnerOf(carPart: CarPart, bolt: number): number?
	local userId = carPart.Model:GetAttribute(PartSharedService:TurnAttribute(bolt))
	return if typeof(userId) == "number" then userId else nil
end

--[[
	Whether another player than this one turns a bolt.
]]
function Module.isTaken(carPart: CarPart, bolt: number): boolean
	local userId = Module.turnerOf(carPart, bolt)
	return userId ~= nil and userId ~= Players.LocalPlayer.UserId
end

--[[
	A name for one bolt among those of all parts.
]]
function Module.boltKey(uid: string, bolt: number): string
	return `{uid}:{bolt}`
end

return Module
