--!strict

const CollectionService = game:GetService("CollectionService")
const TweenService = game:GetService("TweenService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const PartSharedService = require("../PartSharedService")

--[[
	The see-through copy of a carried part that shows where it goes on the car.
	There is one at a time.
]]
local Module = {}

const PULSE = TweenInfo.new(
	0.7,
	Enum.EasingStyle.Sine,
	Enum.EasingDirection.InOut,
	-1, -- for ever
	true
)
-- The carried part is between the player's eyes and the ghost, so it turns
-- this see-through while the ghost is there.
const CARRIED_FADE = 0.6

type Shown = {
	Key: string,
	Copy: Model,
	Pulse: Tween?,
	Carried: Model,
}

local shown: Shown? = nil

local function fadeCarried(model: Model, fade: number)
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.LocalTransparencyModifier = fade
		end
	end
end

-- A copy of the part that nothing can touch and the game does not take for a
-- real one.
local function newCopy(model: Model, colour: Color3): Model
	local copy = model:Clone()
	CollectionService:RemoveTag(copy, PartSharedService.CarPartTag)
	copy.Name = "Ghost"
	for _, thing in copy:GetDescendants() do
		if thing:IsA("BasePart") then
			thing.Anchored = true
			thing.CanCollide = false
			thing.CanQuery = false
			thing.CanTouch = false
			thing.CastShadow = false
			thing.Color = colour
			thing.Material = Enum.Material.SmoothPlastic
			thing.Transparency = 0.72
		elseif thing:IsA("JointInstance") or thing:IsA("WeldConstraint") then
			thing:Destroy()
		end
	end
	return copy
end

local function newOutline(copy: Model, colour: Color3): Highlight
	local outline = Instance.new("Highlight")
	outline.FillColor = colour
	outline.OutlineColor = colour
	outline.FillTransparency = 0.55
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Parent = copy
	return outline
end

function Module:Hide()
	local current = shown
	if current == nil then
		return
	end
	shown = nil
	-- A tween without an end keeps what it moves alive.
	if current.Pulse then
		current.Pulse:Cancel()
	end
	current.Copy:Destroy()
	fadeCarried(current.Carried, 0)
end

--[[
	Shows a part's ghost on a slot in a colour. key names what is shown, so
	the same ghost is not built again while it stays.
]]
function Module:Show(key: string, model: Model, slot: Attachment, colour: Color3)
	if shown and shown.Key == key then
		return
	end
	self:Hide()
	local root = model.PrimaryPart
	local mount = if root then root:FindFirstChild("Mount") else nil
	if mount == nil or not mount:IsA("Attachment") then
		return
	end
	local copy = newCopy(model, colour)
	local outline = newOutline(copy, colour)
	copy:PivotTo(slot.WorldCFrame * mount.CFrame:Inverse())
	copy.Parent = workspace
	local pulse: Tween? = nil
	if not Screen.isCalm() then
		local new = TweenService:Create(outline, PULSE, { FillTransparency = 0.85 })
		new:Play()
		pulse = new
	end
	shown = { Key = key, Copy = copy, Pulse = pulse, Carried = model }
	fadeCarried(model, CARRIED_FADE)
end

return Module
