--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const GlovedHand = require("../GlovedHand")
const HandReach = require("../HandReach")
const ItemSharedService = require("../ItemSharedService")
const isInTheHead = require("./_isInTheHead")

--[[
	The player's own right hand, which comes into the picture in first person and touches
	what they use. The thing doesn't wait for it, and nobody else sees it.
]]
local Module = {}

const STEP = "ReachingHand"
-- Where its sleeve goes to, seen from the eyes, and how many studs of it are there
-- before it fades out
const ELBOW = Vector3.new(0.9, -1.5, 0.3)
const SLEEVE = 0.9
-- The palm looks to the left and down.
const TURNED = CFrame.Angles(0, 0, math.rad(55))

local hand: GlovedHand.GlovedHand? = nil
local colour: Color3? = nil
-- What it goes to, in the world, or nil while it is out of the picture
local place: Vector3? = nil
local startedAt = 0
-- Where it left, and where it is now, both seen from the eyes
local start, now = HandReach.Rest, HandReach.Rest

-- Made once, and again when the player gets another colour in the crew
local function getHand(): GlovedHand.GlovedHand
	local crewColour = ItemSharedService:CrewColour(Players.LocalPlayer)
	local present = hand
	if present and colour == crewColour then
		return present
	elseif present then
		present:Destroy()
	end
	local new = GlovedHand.new({ Colour = crewColour, Sleeve = SLEEVE, Pose = "Flat" })
	hand, colour = new, crewColour
	return new
end

--[[
	Takes the hand out of the picture at once.
]]
function Module:Stop()
	if place then
		place = nil
		now = HandReach.Rest
		RunService:UnbindFromRenderStep(STEP)
		getHand():Show(false)
	end
end

local function step()
	local camera, goal = workspace.CurrentCamera, place
	if camera == nil or goal == nil or not isInTheHead(camera) then
		Module:Stop()
		return
	end
	local eyes = camera.CFrame
	local at = HandReach.at(os.clock() - startedAt, start, HandReach.goalOf(eyes, goal))
	if at == nil then
		Module:Stop()
		return
	end
	now = at
	getHand():Place(eyes * CFrame.lookAt(at, at + (at - ELBOW)) * TURNED, eyes * ELBOW)
end

--[[
	Reaches for this place in the world. A hand that is still out goes on from where it is.
]]
function Module:Reach(to: Vector3)
	local camera = workspace.CurrentCamera
	if camera == nil or not isInTheHead(camera) or Screen.isCalm() then
		return
	end
	local isOut = place ~= nil
	place, startedAt, start = to, os.clock(), now
	if not isOut then
		-- Right after the camera
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, step)
		step()
		getHand():Show(true)
	end
end

return Module
