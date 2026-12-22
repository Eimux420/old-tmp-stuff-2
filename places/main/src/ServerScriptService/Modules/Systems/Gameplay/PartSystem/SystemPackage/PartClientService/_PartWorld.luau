--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const FitRules = require("../FitRules")
const PartSharedService = require("../PartSharedService")

--[[
	Reads the parts and cars near the player from the models the server made.
	Nothing here changes anything.
]]
local Module = {}

-- How far around the player parts are read, in studs. It is more than a car's
-- length and a reach, so every part of a car in reach is among them.
const NEAR = 25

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
}

export type Car = {
	Uid: string,
	Root: BasePart,
	IsFilled: FitRules.IsFilled,
}

-- The root of a part or car near here. A model can stream in before its
-- pieces, so what has no root yet is left out until the next look.
local function rootNear(model: Instance, from: Vector3): BasePart?
	if not model:IsA("Model") or not model:IsDescendantOf(workspace) then
		return nil
	end
	local root = model.PrimaryPart
	return if root and (root.Position - from).Magnitude <= NEAR then root else nil
end

local function readCarPart(model: Model, root: BasePart): CarPart?
	local uid, partType = model:GetAttribute("Uid"), model:GetAttribute("PartType")
	local at, bolts = model:GetAttribute("At"), model:GetAttribute("Bolts")
	if typeof(uid) ~= "string" or typeof(partType) ~= "string" or typeof(at) ~= "string" then
		return nil
	end
	local carUid, slotId = PartSharedService:ReadSlot(at)
	return {
		Uid = uid,
		Type = partType,
		Model = model,
		Root = root,
		At = at,
		CarUid = carUid,
		SlotId = slotId,
		Bolts = if typeof(bolts) == "string" then bolts else "",
	}
end

--[[
	The parts near this place.
]]
function Module.carParts(from: Vector3): { CarPart }
	local list = {}
	for _, model in CollectionService:GetTagged(PartSharedService.CarPartTag) do
		local root = rootNear(model, from)
		local carPart = if root then readCarPart(model :: Model, root) else nil
		if carPart then
			table.insert(list, carPart)
		end
	end
	return list
end

--[[
	The cars near this place, with these parts on them.
]]
function Module.cars(carParts: { CarPart }, from: Vector3): { Car }
	local list = {}
	for _, model in CollectionService:GetTagged(PartSharedService.CarTag) do
		local root = rootNear(model, from)
		local uid, builtIn = model:GetAttribute("Uid"), model:GetAttribute("BuiltIn")
		if root and typeof(uid) == "string" and typeof(builtIn) == "string" then
			local filled: { [string]: boolean? } = {}
			for _, slotId in string.split(builtIn, ",") do
				filled[slotId] = true
			end
			for _, carPart in carParts do
				if carPart.CarUid == uid and carPart.SlotId then
					filled[carPart.SlotId] = true
				end
			end
			table.insert(list, {
				Uid = uid,
				Root = root,
				IsFilled = function(slotId: string): boolean
					return filled[slotId] == true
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
