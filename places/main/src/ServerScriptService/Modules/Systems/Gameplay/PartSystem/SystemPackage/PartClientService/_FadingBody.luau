--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

--[[
	In a small room a wall pushes the camera so near behind the player that their own head
	and shoulders hide the room. So they see through their own body there: the nearer the
	camera, the more. It is only on their own screen.
]]
local Module = {}

-- How many studs the camera is from the eyes when the body begins to fade, and when
-- nothing of it is left
const WHOLE, GONE = 6, 2.5
-- Nobody sees a smaller difference than this.
const LEAST = 0.01
const STEP = "FadingBody"

-- How see-through the body was made here, or nil while another view looks after it
local shown: number? = nil
local isWatching = false

--[[
	How see-through the body is with the camera this many studs away, from 0 to 1.
]]
function Module.fadeAt(distance: number): number
	return math.clamp((WHOLE - distance) / (WHOLE - GONE), 0, 1)
end

-- With only, it leaves out the pieces that somebody else has changed since.
local function paint(body: Model, fade: number, only: number?)
	for _, piece in body:GetDescendants() do
		if piece:IsA("BasePart") or piece:IsA("Decal") then
			if only == nil or math.abs(piece.LocalTransparencyModifier - only) < LEAST then
				-- Parts and decals both have it, but share no class that does.
				(piece :: any).LocalTransparencyModifier = fade
			end
		end
	end
end

--[[
	Makes a body as see-through as it has to be with the camera this many studs away. nil
	means that another view looks after the body, such as Work mode's. Then it only takes
	back what it did here.
]]
function Module:Update(body: Model, distance: number?)
	local before = shown
	if distance == nil then
		shown = nil
		if before and before > 0 then
			paint(body, 0, before)
		end
		return
	end
	local fade = Module.fadeAt(distance)
	shown = fade
	if fade == 0 and before == 0 then
		return
	end
	-- Roblox makes the whole body visible again now and then, so its head tells of all.
	local head = body:FindFirstChild("Head")
	local isDone = head ~= nil
		and head:IsA("BasePart")
		and math.abs(head.LocalTransparencyModifier - fade) < LEAST
	if not isDone then
		paint(body, fade)
	end
end

local function step()
	local player, camera = Players.LocalPlayer, workspace.CurrentCamera
	local body = player.Character
	if body and camera then
		-- Work mode and the van place the camera themselves, and the Kettu's seats and the
		-- beds keep it in the head.
		local isOurs = camera.CameraType == Enum.CameraType.Custom
			and player.CameraMode == Enum.CameraMode.Classic
		local distance = (camera.Focus.Position - camera.CFrame.Position).Magnitude
		Module:Update(body, if isOurs then distance else nil)
	end
end

--[[
	Looks after the player's own body from now on, or no longer. In first person Roblox
	hides it by itself.
]]
function Module:Watch(isNowWatching: boolean)
	if isNowWatching == isWatching then
		return
	end
	isWatching = isNowWatching
	shown = nil
	if isNowWatching then
		-- Not one of the scheduler's loops: it has to come right after Roblox's camera,
		-- which sets the body too, and before the frame is drawn.
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, step)
	else
		RunService:UnbindFromRenderStep(STEP)
	end
end

return Module
