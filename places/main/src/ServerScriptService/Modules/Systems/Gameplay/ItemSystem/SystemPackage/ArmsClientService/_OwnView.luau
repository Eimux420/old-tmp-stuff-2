--!strict

const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const Arms = require("./_Arms")
const HandPlaces = require("../HandPlaces")
const HandSway = require("../HandSway")

--[[
	What a player sees of their own arms, and of the thing in them. Roblox hides the
	whole body in first person, so this shows the arms again right after it. It also
	keeps the thing at the lower edge of the picture, however far up or down they look,
	and lets it swing by its weight. All that is only on this player's screen.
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
local sway = HandSway.new(0)
-- How the body was turned in the last picture, in radians
local facing = 0
local gone: RBXScriptConnection? = nil

-- How far a body is turned to the left, in radians
local function facingOf(body: BasePart): number
	local ahead = body.CFrame.LookVector
	return math.atan2(-ahead.X, -ahead.Z)
end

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
	way += (own:WayTo(raised) - way) * (1 - math.exp(-QUICKNESS * dt))
	if Screen.isCalm() then
		own:Move(way)
		return
	end

	local now = facingOf(body)
	-- The short way round
	local turned = math.atan2(math.sin(now - facing), math.cos(now - facing))
	facing = now
	local velocity = body.AssemblyLinearVelocity
	sway:Update(dt, turned, Vector3.new(velocity.X, 0, velocity.Z).Magnitude)
	local below, behind = sway:At()
	own:Move(way - Vector3.new(0, below, 0), behind)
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
	local body = if own then own.Weld.Part0 else nil
	if own and body then
		arms = own
		way = Vector3.zero
		sway = HandSway.new(own.Mass)
		facing = facingOf(body)
		-- At once, before Work mode opens and notes how the body looks
		gone = own.Weld.AncestryChanged:Connect(stop)
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, follow)
	end
end

return Module
