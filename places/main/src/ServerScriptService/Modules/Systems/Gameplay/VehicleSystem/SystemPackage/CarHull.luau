--!strict

const CollectionService = game:GetService("CollectionService")

const VehicleSharedService = require("./VehicleSharedService")

-- Studs between two cars that count as touching. Fast ones come closer by more than
-- one in a single step.
const GAP = 0.5
-- Studs between the middles of two cars that can't touch
const APART = 45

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

-- The box around the parts that touch the world, seen from the car's block.
function Module.getBox(car: Model, block: BasePart): (CFrame, Vector3)
	local least, most = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, hull in Module.find(car) do
		local place = block.CFrame:ToObjectSpace(hull.CFrame)
		local half = hull.Size / 2
		local reach = half.X * place.RightVector:Abs()
			+ half.Y * place.UpVector:Abs()
			+ half.Z * place.LookVector:Abs()
		least = least:Min(place.Position - reach)
		most = most:Max(place.Position + reach)
	end
	return CFrame.new((least + most) / 2), most - least
end

-- Whether another car touches this box in the world.
function Module.touchesCar(car: Model, place: CFrame, size: Vector3): boolean
	local near: { Instance } = {}
	for _, other in CollectionService:GetTagged(VehicleSharedService.Tag) do
		if
			other ~= car
			and other:IsA("Model")
			and (other:GetPivot().Position - place.Position).Magnitude < APART
		then
			table.insert(near, other)
		end
	end
	if #near == 0 then
		return false
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = near
	params.RespectCanCollide = true
	params.MaxParts = 1
	return #workspace:GetPartBoundsInBox(place, size + 2 * GAP * Vector3.one, params) > 0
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
