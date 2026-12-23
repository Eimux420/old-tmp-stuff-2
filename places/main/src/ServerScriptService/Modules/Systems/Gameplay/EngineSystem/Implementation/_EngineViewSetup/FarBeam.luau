--!strict

const EngineClientService = require("../../SystemPackage/EngineClientService")
const Headlights = require("../Headlights")

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower

-- Studs ahead of the lamps where the road gets light of its own. A light of
-- Roblox reaches 60 studs, and the van's own lamps light the first of them. The
-- last one ends at the 143 studs of file 01, section 12.6.
const STEPS = { 48, 92 }
const HEIGHT = 9
const RANGE = 60
const ANGLE = 95
const BRIGHTNESS = { 4, 6 }
const COLOUR = Color3.fromRGB(255, 236, 200)
-- How far down the light looks, so it falls on the road and not on the trees
const DIP = math.rad(-20)
-- How far over and under the lamps the road can be
const CLIMB = 30
-- Studs from the camera from which on nobody sees the difference
const SEEN = 500

local Module = {}

local function newLight(number: number): (Part, SpotLight)
	local holder = Instance.new("Part")
	holder.Name = "FarBeam"
	holder.Size = Vector3.one * 0.2
	holder.Transparency = 1
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanTouch = false
	holder.CanQuery = false
	holder.CastShadow = false
	local light = Instance.new("SpotLight")
	light.Range = RANGE
	light.Angle = ANGLE
	light.Brightness = BRIGHTNESS[number]
	light.Color = COLOUR
	light.Face = Enum.NormalId.Front
	light.Enabled = false
	light.Parent = holder
	return holder, light
end

--[[
	Makes the headlights of one van reach far, for this player only: invisible
	lights hang over the road ahead of it and go along. One behind a wall or a hill
	stays dark.
]]
function Module.new(engine: Engine): Follower
	local holders: { Part } = {}
	local lights: { SpotLight } = {}
	for number in STEPS do
		holders[number], lights[number] = newLight(number)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { engine.Model }
	params.RespectCanCollide = true

	local function darken(from: number)
		for number = from, #STEPS do
			lights[number].Enabled = false
		end
	end

	local function isSeen(place: Vector3): boolean
		local camera = workspace.CurrentCamera
		return camera ~= nil and (camera.CFrame.Position - place).Magnitude < SEEN
	end

	return {
		Step = function(_dt: number)
			local left = engine.Model:FindFirstChild("headlight_l", true)
			local right = engine.Model:FindFirstChild("headlight_r", true)
			if
				not (left and left:IsA("Attachment") and right and right:IsA("Attachment"))
				or not Headlights.isOn(engine.Model)
			then
				darken(1)
				return
			end
			local frame = engine.Model:GetPivot()
			local ahead = frame.LookVector * Vector3.new(1, 0, 1)
			if ahead.Magnitude < 0.1 or not isSeen(frame.Position) then
				darken(1)
				return
			end
			local way = ahead.Unit
			-- Before the lamps, so nobody who sits in the van is in the way
			local from = (left.WorldPosition + right.WorldPosition) / 2 + way + Vector3.yAxis
			for number, distance in STEPS do
				local over = from + distance * way + CLIMB * Vector3.yAxis
				local ground = workspace:Raycast(over, -2 * CLIMB * Vector3.yAxis, params)
				local place = if ground then ground.Position + HEIGHT * Vector3.yAxis else nil
				if place == nil or workspace:Raycast(from, place - from, params) then
					darken(number)
					return
				end
				holders[number].CFrame = CFrame.lookAlong(place, way) * CFrame.Angles(DIP, 0, 0)
				holders[number].Parent = workspace
				lights[number].Enabled = true
			end
		end,
		Destroy = function()
			for _, holder in holders do
				holder:Destroy()
			end
		end,
	}
end

return Module
