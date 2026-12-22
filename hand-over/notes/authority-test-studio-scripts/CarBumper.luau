--!strict

const PhysicsService = game:GetService("PhysicsService")

const CARS = "Cars"
const BUMPERS = "CarBumpers"
-- Studs, more than a car can be long or wide
const HEIGHT = 16

--[[
	What a car hits another car with: a tall box round its body, which only the
	boxes of other cars can touch.

	When two computers each move one car of a crash, the cars get a stud or two
	into each other. Roblox pushes them apart the shortest way. A car's body is
	2 studs high, so that way was up, and it threw one of the cars 10 m high.
]]
local Module = {}

-- The group of a car's body. A ray of this group goes through every car.
Module.CarGroup = CARS

-- For the server, before the first car.
function Module.registerGroups()
	for _, name in { CARS, BUMPERS } do
		if not PhysicsService:IsCollisionGroupRegistered(name) then
			PhysicsService:RegisterCollisionGroup(name)
		end
	end
	PhysicsService:CollisionGroupSetCollidable(CARS, CARS, false)
	PhysicsService:CollisionGroupSetCollidable(CARS, BUMPERS, false)
	PhysicsService:CollisionGroupSetCollidable(BUMPERS, "Default", false)
end

function Module.add(model: Model, block: BasePart)
	local least, most = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.CanCollide then
			local middle = block.CFrame:PointToObjectSpace(part.Position)
			least = least:Min(middle - part.Size / 2)
			most = most:Max(middle + part.Size / 2)
			part.CollisionGroup = CARS
		end
	end
	if least.X > most.X then
		return
	end

	local bumper = Instance.new("Part")
	bumper.Name = "Bumper"
	bumper.CollisionGroup = BUMPERS
	bumper.Transparency = 1
	bumper.CastShadow = false
	bumper.CanTouch = false
	bumper.Massless = true
	bumper.Size = Vector3.new(most.X - least.X, HEIGHT, most.Z - least.Z)
	bumper.CFrame = block.CFrame * CFrame.new((least + most) / 2)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = block
	weld.Part1 = bumper
	weld.Parent = bumper
	bumper.Parent = model
end

return Module
