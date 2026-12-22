--!strict

const CollectionService = game:GetService("CollectionService")
const TweenService = game:GetService("TweenService")

const PartSharedService = require("../PartSharedService")
const Screen = require("./Screen")

--[[
	The see-through copy of a carried part that shows where it goes on the car.
	There is one at a time.
]]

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

local Module = {}

local shown: Model? = nil
local shownKey = ""
local carried: Model? = nil

local function fadeCarried(model: Model, fade: number)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = fade
		end
	end
end

-- A copy of the part that nothing can touch and the game does not take for a
-- real one.
local function makeCopy(model: Model, color: Color3): Model
	local copy = model:Clone()
	CollectionService:RemoveTag(copy, PartSharedService.ITEM_TAG)
	copy.Name = "Ghost"
	for _, thing in copy:GetDescendants() do
		if thing:IsA("BasePart") then
			thing.Anchored = true
			thing.CanCollide = false
			thing.CanQuery = false
			thing.CanTouch = false
			thing.CastShadow = false
			thing.Color = color
			thing.Material = Enum.Material.SmoothPlastic
			thing.Transparency = 0.72
		elseif thing:IsA("JointInstance") or thing:IsA("WeldConstraint") then
			thing:Destroy()
		end
	end
	local outline = Instance.new("Highlight")
	outline.FillColor = color
	outline.OutlineColor = color
	outline.FillTransparency = 0.55
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.Parent = copy
	if not Screen.isCalm() then
		TweenService:Create(outline, PULSE, { FillTransparency = 0.85 }):Play()
	end
	return copy
end

function Module.hide()
	if shown then
		shown:Destroy()
		shown = nil
	end
	if carried then
		fadeCarried(carried, 0)
		carried = nil
	end
	shownKey = ""
end

--[[
	Shows a part's ghost on a slot in a colour. key names what is shown, so
	the same ghost is not built again while it stays.
]]
function Module.show(key: string, model: Model, slot: Attachment, color: Color3)
	if key == shownKey then
		return
	end
	Module.hide()
	local root = model.PrimaryPart
	local mount = if root then root:FindFirstChild("Mount") else nil
	if mount == nil or not mount:IsA("Attachment") then
		return
	end
	local copy = makeCopy(model, color)
	copy:PivotTo(slot.WorldCFrame * mount.CFrame:Inverse())
	copy.Parent = workspace
	shown = copy
	shownKey = key
	carried = model
	fadeCarried(model, CARRIED_FADE)
end

return Module
