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

-- From the front and a little from above
const SEEN_FROM = Vector3.new(0.35, 0.75, 1).Unit
const FIELD_OF_VIEW = 25
-- How much of the picture stays free around the model
const ROOM = 1.08

--[[
	How far away the camera is, so that something of this size fits.
]]
function Module.distance(size: Vector3): number
	return size.Magnitude / 2 * ROOM / math.sin(math.rad(FIELD_OF_VIEW / 2))
end

--[[
	A component. It fills its parent. A model that isn't finished leaves it empty.
]]
function Module.picture(name: string): Instance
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
	const box, size = model:GetBoundingBox()
	const camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	const from = box:PointToWorldSpace(SEEN_FROM * Module.distance(size))
	camera.CFrame = CFrame.lookAt(from, box.Position)
	model.Parent, camera.Parent = frame, frame
	frame.CurrentCamera = camera
	-- Without this it is grey for a second when it is first seen.
	task.spawn(function()
		ContentProvider:PreloadAsync({ model })
	end)
	return frame
end

return Module
