--!strict

const RunService = game:GetService("RunService")

const Arms = require("./_Arms")
const HandPlaces = require("../HandPlaces")

--[[
	What a player sees of their own arms, and of the thing in them, through their own
	eyes. Roblox hides the whole body in first person, so this shows the arms again
	right after it. It also keeps the thing at the lower edge of the picture, however
	far up or down they look. Both are only on this player's screen.
]]
local Module = {}

const STEP = "OwnArms"
-- How much nearer to the body the thing comes for each stud that it goes down, so
-- that the arms still reach it
const NEARER = 0.6
-- How quickly the thing follows the eyes: the higher, the quicker
const QUICKNESS = 14
-- With the eyes nearer than this to what they turn around, it is first person.
const IN_THE_HEAD = 1

local arms: Arms.Arms? = nil
-- How much higher the thing is now than where the server holds it
local lift = 0
local gone: RBXScriptConnection? = nil

local function stop()
	local own = arms
	if own == nil then
		return
	end
	arms = nil
	RunService:UnbindFromRenderStep(STEP)
	if gone then
		gone:Disconnect()
		gone = nil
	end
	own.Weld.C0 = own.Held
	-- Roblox hides the body only when the view changes. So the arms get what the rest
	-- of the body has now.
	local torso = own.Character:FindFirstChild("UpperTorso")
	if torso and torso:IsA("BasePart") then
		for _, piece in own.Pieces do
			piece.LocalTransparencyModifier = torso.LocalTransparencyModifier
		end
	end
end

local function follow(dt: number)
	local own, camera = arms, workspace.CurrentCamera
	local body = if own then own.Weld.Part0 else nil
	if own == nil or body == nil or camera == nil then
		return
	end
	local eyes = camera.CFrame
	local goal = 0
	if (camera.Focus.Position - eyes.Position).Magnitude < IN_THE_HEAD then
		for _, piece in own.Pieces do
			piece.LocalTransparencyModifier = 0
		end
		local height = body.CFrame:PointToObjectSpace(eyes.Position).Y
		goal = HandPlaces.lift(own.Middle, own.Half, height, math.asin(eyes.LookVector.Y))
	end
	if math.abs(goal - lift) > 0.001 then
		lift += (goal - lift) * (1 - math.exp(-QUICKNESS * dt))
		own.Weld.C0 = CFrame.new(0, lift, math.max(0, -lift) * NEARER) * own.Held
	end
end

--[[
	Shows these arms to the player whose they are, or stops it with nil. It stops by
	itself once the thing has left the hands.
]]
function Module:Watch(own: Arms.Arms?)
	if own == arms then
		return
	end
	stop()
	if own then
		arms = own
		lift = 0
		-- At once, before Work mode opens and notes how the body looks
		gone = own.Weld.AncestryChanged:Connect(stop)
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, follow)
	end
end

return Module
