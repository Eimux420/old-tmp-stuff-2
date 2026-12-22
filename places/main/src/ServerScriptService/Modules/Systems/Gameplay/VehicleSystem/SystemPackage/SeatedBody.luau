--!strict

const FOLDER_NAME = "NoCarCollision"

--[[
	The body of somebody who sits in a car. It weighs nothing, because the
	driving physics goes by the car's own numbers: a body that Roblox weighs
	would tip the car to its side.

	It also goes through the car, for a while after it gets up too. On their own
	device a player stands beside the car at once. The server and the driver see
	them in the seat a moment longer, and the car would jump into the air there.
]]
local Module = {}
Module.__index = Module

export type SeatedBody = typeof(setmetatable(
	{} :: {
		_Character: Model,
		-- The parts of the car that touch the world
		_Hulls: { BasePart },
		-- The parts of the body, and whether each was massless before
		_Parts: { [BasePart]: boolean },
		-- Sees what the player takes in hand while they sit
		_Added: RBXScriptConnection,
		_NoCollision: Folder,
	},
	Module
))

-- For the server. The devices get what it does to the body from there.
function Module.new(character: Model, car: Model): SeatedBody
	local hulls: { BasePart } = {}
	for _, item in car:GetDescendants() do
		if item:IsA("BasePart") and item.CanCollide then
			table.insert(hulls, item)
		end
	end

	local parts: { [BasePart]: boolean } = {}
	local noCollision = Instance.new("Folder")
	noCollision.Name = FOLDER_NAME
	local function take(item: Instance)
		if not item:IsA("BasePart") or parts[item] ~= nil then
			return
		end
		parts[item] = item.Massless
		item.Massless = true
		for _, hull in hulls do
			local pair = Instance.new("NoCollisionConstraint")
			pair.Part0 = hull
			pair.Part1 = item
			pair.Parent = noCollision
		end
	end
	for _, item in character:GetDescendants() do
		take(item)
	end
	noCollision.Parent = character

	return setmetatable({
		_Character = character,
		_Hulls = hulls,
		_Parts = parts,
		_Added = character.DescendantAdded:Connect(take),
		_NoCollision = noCollision,
	}, Module)
end

-- Gives the body its weight back. It goes through the car until Destroy.
function Module.GetUp(self: SeatedBody)
	self._Added:Disconnect()
	for part, wasMassless in self._Parts do
		part.Massless = wasMassless
	end
end

function Module.IsInside(self: SeatedBody): boolean
	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.FilterDescendantsInstances = { self._Character }
	for _, hull in self._Hulls do
		if #workspace:GetPartBoundsInBox(hull.CFrame, hull.Size, overlapParams) > 0 then
			return true
		end
	end
	return false
end

-- Makes the car solid again for a body that got up.
function Module.Destroy(self: SeatedBody)
	self._NoCollision:Destroy()
end

--[[
	Makes the car solid again on the player's own device only, as soon as they
	stand beside it there.
]]
function Module.makeSolid(character: Model)
	for _, child in character:GetChildren() do
		if child.Name == FOLDER_NAME then
			child:Destroy()
		end
	end
end

return Module
