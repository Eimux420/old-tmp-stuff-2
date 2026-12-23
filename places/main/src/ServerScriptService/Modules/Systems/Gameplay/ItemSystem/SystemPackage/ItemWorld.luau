--!strict

const CollectionService = game:GetService("CollectionService")

const ItemSharedService = require("./ItemSharedService")

--[[
	Reads the things and the vehicles near a player from the models that the
	server made. Nothing here changes anything.
]]
local Module = {}

-- How far around the player things are read, in studs. It is more than a car's
-- length and a reach, so everything on a car in reach is among them.
const NEAR = 25

export type Thing = {
	Uid: string,
	Type: string,
	Model: Model,
	Root: BasePart,
	At: string,
}

export type Vehicle = {
	Uid: string,
	Root: BasePart,
	-- Its cargo places, in order
	Points: { Attachment },
}

--[[
	The root of a model near this place. A model can stream in before its pieces,
	so one that has no root yet is left out until the next look.
]]
function Module.rootNear(model: Instance, from: Vector3): BasePart?
	if not model:IsA("Model") or not model:IsDescendantOf(workspace) then
		return nil
	end
	local root = model.PrimaryPart
	return if root and (root.Position - from).Magnitude <= NEAR then root else nil
end

function Module.things(from: Vector3): { Thing }
	local list: { Thing } = {}
	for _, model in CollectionService:GetTagged(ItemSharedService.Tag) do
		local root = Module.rootNear(model, from)
		if root == nil then
			continue
		end
		local uid, partType = model:GetAttribute("Uid"), model:GetAttribute("PartType")
		local at = model:GetAttribute("At")
		if typeof(uid) == "string" and typeof(partType) == "string" and typeof(at) == "string" then
			table.insert(list, {
				Uid = uid,
				Type = partType,
				Model = model :: Model,
				Root = root,
				At = at,
			})
		end
	end
	return list
end

function Module.vehicles(from: Vector3): { Vehicle }
	local list: { Vehicle } = {}
	for _, model in CollectionService:GetTagged(ItemSharedService.CargoTag) do
		local root = Module.rootNear(model, from)
		local uid = model:GetAttribute("Uid")
		if root and typeof(uid) == "string" then
			table.insert(
				list,
				{ Uid = uid, Root = root, Points = ItemSharedService:CargoPoints(root) }
			)
		end
	end
	return list
end

return Module
