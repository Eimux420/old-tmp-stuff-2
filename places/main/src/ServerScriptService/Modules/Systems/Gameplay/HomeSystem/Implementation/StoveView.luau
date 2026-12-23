--!strict

--[[
	What everybody sees of a stove and its woodbox: the fire behind the door,
	its light in the room, and how many logs are left. The finished stove has a
	door of its own, and glows behind it.
]]
local Module = {}

const DOOR = Vector3.new(1.5, 1.1, 0.1)
const DOOR_HEIGHT = 1.9 -- of its middle, over the stove's foot
const EMBERS = Color3.fromRGB(255, 122, 40)
const COLD_IRON = Color3.fromRGB(26, 26, 29)
const FIRE_LIGHT = Color3.fromRGB(255, 158, 84)

-- What the glowing parts of the finished stove are called
const GLOW = "^Glow"

export type StoveView = {
	Door: Part,
	Fire: Fire,
	Light: PointLight,
	Logs: { BasePart },
	-- The glow of the finished stove, or empty for the grey one
	Glow: { BasePart },
}

local function buildDoor(stove: Model): Part
	-- The block, and not all of the model: a finished stove has its pipe in it.
	local block = stove.PrimaryPart
	assert(block, "a stove has its block")
	local middle, size = block.CFrame, block.Size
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
	local glow: { BasePart } = {}
	for _, part in stove:GetDescendants() do
		if part:IsA("BasePart") and string.find(part.Name, GLOW) then
			part.Color = EMBERS
			table.insert(glow, part)
		end
	end
	if #glow > 0 then
		-- The button stays on it.
		door.Transparency = 1
	end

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
			-- A finished log lies in the block it hides.
			table.insert(logs, part:FindFirstChildWhichIsA("BasePart", true) or part)
		end
	end
	table.sort(logs, function(a: BasePart, b: BasePart)
		return a.Position.Y < b.Position.Y
	end)

	door.Parent = stove
	return { Door = door, Fire = fire, Light = light, Logs = logs, Glow = glow }
end

function Module.show(view: StoveView, isBurning: boolean, logs: number)
	-- Its flames would come out through the iron of the finished stove.
	view.Fire.Enabled = isBurning and #view.Glow == 0
	for _, part in view.Glow do
		part.Transparency = if isBurning then 0 else 1
	end
	view.Light.Enabled = isBurning
	view.Door.Color = if isBurning then EMBERS else COLD_IRON
	view.Door.Material = if isBurning then Enum.Material.Neon else Enum.Material.Metal
	for index, log in view.Logs do
		log.Transparency = if index <= logs then 0 else 1
	end
end

return Module
