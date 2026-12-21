--!strict

const CollectionService = game:GetService("CollectionService")
const Workspace = game:GetService("Workspace")

const FitRules = require("../FitRules")
const PartSharedService = require("../PartSharedService")

--[[
	Reads the parts and cars near the player from the models the server made.
	Nothing here changes anything.
]]

export type Item = {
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

local Module = {}

-- A streamed-in model may come before its parts, so what has no root yet is
-- left out until the next look.
local function readItem(model: Instance): Item?
	if not model:IsA("Model") or not model:IsDescendantOf(Workspace) then
		return nil
	end
	local root = model.PrimaryPart
	local uid, partType = model:GetAttribute("Uid"), model:GetAttribute("PartType")
	local at, bolts = model:GetAttribute("At"), model:GetAttribute("Bolts")
	if
		root == nil
		or typeof(uid) ~= "string"
		or typeof(partType) ~= "string"
		or typeof(at) ~= "string"
	then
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

function Module.items(): { Item }
	local list = {}
	for _, model in CollectionService:GetTagged(PartSharedService.ITEM_TAG) do
		local item = readItem(model)
		if item then
			table.insert(list, item)
		end
	end
	return list
end

function Module.cars(items: { Item }): { Car }
	local list = {}
	for _, model in CollectionService:GetTagged(PartSharedService.CAR_TAG) do
		local root = if model:IsA("Model") then model.PrimaryPart else nil
		local uid, builtIn = model:GetAttribute("Uid"), model:GetAttribute("BuiltIn")
		if root and typeof(uid) == "string" and typeof(builtIn) == "string" then
			local filled: { [string]: boolean } = {}
			for _, slotId in string.split(builtIn, ",") do
				filled[slotId] = true
			end
			for _, item in items do
				if item.CarUid == uid and item.SlotId then
					filled[item.SlotId] = true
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

--[[
	The part's bolt points, in order.
]]
function Module.boltPoints(item: Item): { Attachment }
	local points = {}
	while true do
		local point = item.Root:FindFirstChild(`Bolt{#points + 1}`)
		if point == nil or not point:IsA("Attachment") then
			return points
		end
		table.insert(points, point)
	end
end

--[[
	The user id of the player who turns a bolt, if someone does.
]]
function Module.turnerOf(item: Item, bolt: number): number?
	local userId = item.Model:GetAttribute(PartSharedService:TurnAttribute(bolt))
	return if typeof(userId) == "number" then userId else nil
end

return Module
