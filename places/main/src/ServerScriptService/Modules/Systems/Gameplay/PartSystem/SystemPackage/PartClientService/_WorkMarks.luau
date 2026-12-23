--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

const WaitingWork = require("./_WaitingWork")

--[[
	The small wrench over each place where work waits. It is yellow where bolts
	are loose, and grey where a part is missing. It takes no taps.
]]
local Module = {}

const SIZE = 30
-- Studs over the place, so it does not cover the part.
const LIFT = Vector3.new(0, 1.3, 0)
-- Under everything else on the screen
const ORDER = -2

type Mark = { Frame: Frame, Ring: UIStroke, Point: Attachment }

local marks: { [string]: Mark? } = {}
local screen: ScreenGui? = nil
local moving: RBXScriptConnection? = nil

local function getScreen(): ScreenGui
	local present = screen
	if present then
		return present
	end
	local new = Instance.new("ScreenGui")
	new.Name = "WorkMarks"
	new.DisplayOrder = ORDER
	new.ResetOnSpawn = false
	-- The space WorldToViewportPoint answers in
	new.ScreenInsets = Enum.ScreenInsets.None
	new.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	screen = new
	return new
end

local function newMark(point: Attachment): Mark
	local frame = Instance.new("Frame")
	frame.Name = "WorkMark"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = UDim2.fromOffset(SIZE, SIZE)
	frame.BackgroundColor3 = Theme.Panel
	frame.BackgroundTransparency = Theme.PanelTransparency
	frame.Visible = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	local scale = Instance.new("UIScale")
	scale.Scale = Screen.scale()
	scale.Parent = frame
	local ring = Instance.new("UIStroke")
	ring.Thickness = 2
	ring.Parent = frame
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "🔧"
	label.TextSize = 15
	label.Parent = frame
	frame.Parent = getScreen()
	return { Frame = frame, Ring = ring, Point = point }
end

-- Moves the marks with the camera.
local function follow()
	local camera = workspace.CurrentCamera
	for _, mark in marks do
		if mark then
			local at, isOnScreen = camera:WorldToViewportPoint(mark.Point.WorldPosition + LIFT)
			mark.Frame.Visible = isOnScreen
			mark.Frame.Position = UDim2.fromOffset(at.X, at.Y)
		end
	end
end

--[[
	Shows marks on these places, and on no others.
]]
function Module:Show(places: { WaitingWork.Place })
	local present: { [string]: boolean? } = {}
	for _, place in places do
		present[place.Key] = true
		local mark = marks[place.Key]
		if mark == nil or mark.Point ~= place.Point then
			-- A car that was built again has the same id and new points.
			if mark then
				mark.Frame:Destroy()
			end
			mark = newMark(place.Point)
			marks[place.Key] = mark
		end
		assert(mark, "newMark always gives one")
		mark.Ring.Color = if place.IsLoose then Theme.Yellow else Theme.Quiet
	end
	for key, mark in marks do
		if mark and not present[key] then
			mark.Frame:Destroy()
			marks[key] = nil
		end
	end
	if #places > 0 and moving == nil then
		moving = RunService.PreRender:Connect(follow)
	elseif #places == 0 and moving then
		moving:Disconnect()
		moving = nil
	end
end

return Module
