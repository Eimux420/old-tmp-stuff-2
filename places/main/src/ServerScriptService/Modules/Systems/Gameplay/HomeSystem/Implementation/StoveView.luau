--!strict

--[[
	What everybody sees of a stove and its woodbox: the fire behind the door,
	its light in the room, and how many logs are left.
]]
local Module = {}

const DOOR = Vector3.new(1.5, 1.1, 0.1)
const DOOR_HEIGHT = 1.9 -- of its middle, over the stove's foot
const EMBERS = Color3.fromRGB(255, 122, 40)
const COLD_IRON = Color3.fromRGB(26, 26, 29)
const FIRE_LIGHT = Color3.fromRGB(255, 158, 84)

export type StoveView = { Door: Part, Fire: Fire, Light: PointLight, Logs: { BasePart } }

local function buildDoor(stove: Model): Part
	local middle, size = stove:GetBoundingBox()
	local door = Instance.new("Part")
	door.Name = "FireDoor"
	door.Size = DOOR
	door.Anchored = true
	door.CanCollide = false
	-- The front of a stove is its -Z.
	door.CFrame = middle * CFrame.new(0, DOOR_HEIGHT - size.Y / 2, -size.Z / 2 - DOOR.Z / 2)
	return door
end

function Module.new(stove: Model, woodbox: Model?): StoveView
	local door = buildDoor(stove)

	local fire = Instance.new("Fire")
	fire.Size = 2
	fire.Heat = 2
	fire.Parent = door

	local light = Instance.new("PointLight")
	light.Color = FIRE_LIGHT
	light.Range = 18
	light.Brightness = 1.6
	light.Shadows = true
	light.Parent = door

	-- The lowest ones go last.
	local logs: { BasePart } = {}
	local pieces: { Instance } = if woodbox then woodbox:GetChildren() else {}
	for _, part in pieces do
		if part.Name == "Log" and part:IsA("BasePart") then
			table.insert(logs, part)
		end
	end
	table.sort(logs, function(a: BasePart, b: BasePart)
		return a.Position.Y < b.Position.Y
	end)

	door.Parent = stove
	return { Door = door, Fire = fire, Light = light, Logs = logs }
end

function Module.show(view: StoveView, isBurning: boolean, logs: number)
	view.Fire.Enabled = isBurning
	view.Light.Enabled = isBurning
	view.Door.Color = if isBurning then EMBERS else COLD_IRON
	view.Door.Material = if isBurning then Enum.Material.Neon else Enum.Material.Metal
	for index, log in view.Logs do
		log.Transparency = if index <= logs then 0 else 1
	end
end

return Module
