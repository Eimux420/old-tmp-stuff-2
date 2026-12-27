--!strict

const ContentProvider = game:GetService("ContentProvider")

const Models = require("../Models")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A picture of one of the finished models, such as a loaf of bread. It is drawn
	from the model itself, so it changes with it. Put it only on what is open for a
	while: each one costs a phone some drawing.
]]
local Module = {}

-- Where the camera is for a thing that lies on its side, or that shows one face.
-- From and Up are ways from the model's attachment Mount, or from its pivot if it has
-- none.
export type View = {
	From: Vector3,
	-- What is up in the picture
	Up: Vector3,
	-- How wide the picture is, in parts of its height
	Shape: number,
}

-- From the front and a little from above
const SEEN_FROM = Vector3.new(0.35, 0.75, 1).Unit
const FIELD_OF_VIEW = 25
-- How much of the picture stays free around the model
const ROOM = 1.08
-- Which way the light goes in a View, seen from its camera: in from the top left
const LIGHT = Vector3.new(0.5, -0.8, -1)

--[[
	How far away the camera is, so that something of this size fits.
]]
function Module.distance(size: Vector3): number
	return size.Magnitude / 2 * ROOM / math.sin(math.rad(FIELD_OF_VIEW / 2))
end

--[[
	How wide, high and deep a box of this size looks that is turned like this for the
	camera.
]]
function Module.sizeSeen(turned: CFrame, size: Vector3): Vector3
	return (turned.XVector * size.X):Abs()
		+ (turned.YVector * size.Y):Abs()
		+ (turned.ZVector * size.Z):Abs()
end

--[[
	How far the camera is from the middle of what looks this wide, high and deep, so
	that it fills a picture of this shape.
]]
function Module.distanceTo(seen: Vector3, shape: number): number
	const half = math.max(seen.Y, seen.X / shape) / 2 * ROOM
	return half / math.tan(math.rad(FIELD_OF_VIEW / 2)) + seen.Z / 2
end

local function mountOf(model: Model): CFrame
	const mount = model:FindFirstChild("Mount", true)
	if mount and mount:IsA("Attachment") then
		return (mount.Parent :: BasePart).CFrame * mount.CFrame
	end
	return model:GetPivot()
end

local function cameraOf(model: Model, view: View): CFrame
	const box, size = model:GetBoundingBox()
	const mount = mountOf(model)
	const from, up = mount:VectorToWorldSpace(view.From), mount:VectorToWorldSpace(view.Up)
	const facing = CFrame.lookAt(box.Position, box.Position - from, up)
	const seen = Module.sizeSeen(facing:ToObjectSpace(box), size)
	return facing * CFrame.new(0, 0, Module.distanceTo(seen, view.Shape))
end

--[[
	A component. It fills its parent. A model that isn't finished leaves it empty.
]]
function Module.picture(name: string, view: View?): Instance
	const frame = create("ViewportFrame")({
		Name = "ModelPicture",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 165, 155),
		LightColor = Color3.fromRGB(255, 244, 224),
		LightDirection = Vector3.new(-0.5, -1, -0.8),
	} :: any) :: ViewportFrame
	if not Models:Has(name) then
		return frame
	end
	const model = Models:Get(name, function()
		return Instance.new("Model")
	end)
	const camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	if view then
		camera.CFrame = cameraOf(model, view)
		frame.LightDirection = camera.CFrame:VectorToWorldSpace(LIGHT)
	else
		const box, size = model:GetBoundingBox()
		const from = box:PointToWorldSpace(SEEN_FROM * Module.distance(size))
		camera.CFrame = CFrame.lookAt(from, box.Position)
	end
	model.Parent, camera.Parent = frame, frame
	frame.CurrentCamera = camera
	-- Without this it is grey for a second when it is first seen.
	task.spawn(function()
		ContentProvider:PreloadAsync({ model })
	end)
	return frame
end

return Module
