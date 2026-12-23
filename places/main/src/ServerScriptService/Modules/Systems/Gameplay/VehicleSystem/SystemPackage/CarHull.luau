--!strict

--[[
	The parts of a car that touch the world, and who goes through them.
]]
local Module = {}

function Module.find(car: Model): { BasePart }
	local hulls: { BasePart } = {}
	for _, item in car:GetDescendants() do
		if item:IsA("BasePart") and item.CanCollide then
			table.insert(hulls, item)
		end
	end
	return hulls
end

-- Lets a part go through the hulls for as long as the folder is there.
function Module.letThrough(hulls: { BasePart }, part: BasePart, folder: Folder)
	for _, hull in hulls do
		local pair = Instance.new("NoCollisionConstraint")
		pair.Part0 = hull
		pair.Part1 = part
		pair.Parent = folder
	end
end

return Module
