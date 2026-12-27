--!strict

const RunService = game:GetService("RunService")

const Arms = require("./_Arms")
const HandPlaces = require("../HandPlaces")

--[[
	What a player sees of their own arms, and of the thing in them. Roblox hides the
	whole body in first person, so this shows the arms again right after it. It also
	keeps the thing at the lower edge of the picture, however far up or down they look.
	Both are only on this player's screen.
]]
local Module = {}

const STEP = "OwnArms"
-- How quickly the thing follows the eyes: the higher, the quicker
const QUICKNESS = 14
-- With the eyes nearer than this to what they turn around, it is first person.
const IN_THE_HEAD = 1

local arms: Arms.Arms? = nil
-- Where the thing is now, from where the server holds it
local way = Vector3.zero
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
	local raised = 0
	if (camera.Focus.Position - eyes.Position).Magnitude < IN_THE_HEAD then
		for _, piece in own.Pieces do
			piece.LocalTransparencyModifier = 0
		end
		-- As near as it is now, and as high as the server holds it
		local middle = own.Middle + Vector3.new(0, 0, way.Z)
		local height = body.CFrame:PointToObjectSpace(eyes.Position).Y
		raised = HandPlaces.lift(middle, own.Half, height, math.asin(eyes.LookVector.Y))
	end
	local goal = own:WayTo(raised)
	if (goal - way).Magnitude > 0.001 then
		way += (goal - way) * (1 - math.exp(-QUICKNESS * dt))
		own:Move(way)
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
		way = Vector3.zero
		-- At once, before Work mode opens and notes how the body looks
		gone = own.Weld.AncestryChanged:Connect(stop)
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, follow)
	end
end

return Module
