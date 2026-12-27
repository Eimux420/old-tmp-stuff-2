--!strict

const CarDoors = require("./CarDoors")
const SeatedBody = require("./SeatedBody")

-- Studs from the car's middle to where the player stands, to the side and up
const STEP_OUT = Vector2.new(5.5, 3.5)
-- Studs further back beside a door that opens by itself, which would swing through
-- their arm
const CLEAR_OF_DOOR = 1.7
-- Studs of room a player needs around them
const ROOM = 1.5
-- Studs above the roof, for a car with something on both sides
const CLIMB_OUT = 4

--[[
	Puts a player who gets out of a seat beside their car, on the seat's side.
	The car's body would push them out of itself in any direction, and the speed
	of a rolling car would trip them.
]]
local function standBeside(humanoid: Humanoid, seat: BasePart)
	local model = seat:FindFirstAncestorOfClass("Model")
	local character = humanoid.Parent
	local root = humanoid.RootPart
	if not (model and character and character:IsA("Model") and root) or humanoid.Health <= 0 then
		return
	end
	local frame = model:GetPivot()
	local block = model.PrimaryPart
	local back = if block and CarDoors.find(seat, block) then CLEAR_OF_DOOR else 0
	local side = if frame:PointToObjectSpace(seat.Position).X < 0 then -1 else 1
	local across = frame.RightVector * Vector3.new(side, 0, side)
	local outward = if across.Magnitude > 0.1 then across.Unit else Vector3.xAxis
	local rayParams = RaycastParams.new()
	rayParams.FilterDescendantsInstances = { model, character }
	rayParams.RespectCanCollide = true

	local from = frame:PointToWorldSpace(Vector3.zAxis * back) + Vector3.new(0, STEP_OUT.Y, 0)
	local place = frame.Position + Vector3.new(0, model:GetExtentsSize().Y + CLIMB_OUT, 0)
	for _, way in { outward, -outward } do
		if not workspace:Spherecast(from, ROOM, way * STEP_OUT.X, rayParams) then
			place = from + way * STEP_OUT.X
			break
		end
	end
	character:PivotTo(CFrame.lookAlong(place, outward))
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	SeatedBody.makeSolid(character)
end

return standBeside
