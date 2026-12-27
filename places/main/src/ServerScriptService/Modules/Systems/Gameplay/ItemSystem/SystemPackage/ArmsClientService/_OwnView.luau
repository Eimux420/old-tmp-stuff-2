--!strict

const RunService = game:GetService("RunService")

const Arms = require("./_Arms")

--[[
	What a player sees of their own arms and of the thing in them through their own
	eyes. Roblox hides the whole body in first person, in every frame, so this shows
	the arms again right after it. It also lifts the thing into the picture. Both
	are only on this player's screen.
]]
local Module = {}

const STEP = "OwnArms"
-- Where the thing goes in first person, from where it is held
const LIFT = Vector3.new(0, 0.45, 0.2)
-- How quickly it gets there: the share of the way that is left after a second
const LEFT_AFTER_SECOND = 0.00001
-- With the eyes nearer than this to what they turn around, it is first person.
const IN_THE_HEAD = 1

local arms: Arms.Arms? = nil
local weld: Weld? = nil
-- Where the server's weld holds the thing, and how much of the lift there is now
local held = CFrame.identity
local lifted = 0

local function isFirstPerson(): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil
		and (camera.Focus.Position - camera.CFrame.Position).Magnitude < IN_THE_HEAD
end

local function follow(dt: number)
	local own = arms
	if own == nil then
		return
	end
	local isInside = isFirstPerson()
	if isInside then
		for _, piece in own.Pieces do
			piece.LocalTransparencyModifier = 0
		end
	end
	local goal = if isInside then 1 else 0
	if weld and lifted ~= goal then
		lifted = goal + (lifted - goal) * LEFT_AFTER_SECOND ^ dt
		if math.abs(lifted - goal) < 0.002 then
			lifted = goal
		end
		weld.C0 = CFrame.new(LIFT * lifted) * held
	end
end

--[[
	Shows these arms to the player whose they are, or stops it with nil.
]]
function Module:Watch(own: Arms.Arms?)
	if own == arms then
		return
	end
	if arms then
		RunService:UnbindFromRenderStep(STEP)
		-- Roblox hides them again in the next frame, or shows them as before.
	end
	arms = own
	weld = nil
	lifted = 0
	if own then
		local joint = own.Root:FindFirstChild("Held")
		if joint and joint:IsA("Weld") then
			weld = joint
			held = joint.C0
		end
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, follow)
	end
end

return Module
