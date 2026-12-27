--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

const WaitingWork = require("./_WaitingWork")

--[[
	The small wrench on a piece of tape over each place where work waits. The tape
	is cream where bolts are to turn, and grey where a part is missing. It takes no
	taps.
]]
local Module = {}

const SIZE = Vector2.new(38, 30)
-- In units, and how far it is turned
const WRENCH, WRENCH_TURN = Vector2.new(30, 11), -28
-- Studs over the place, so it does not cover the part.
const LIFT = Vector3.new(0, 1.3, 0)
-- Under everything else on the screen
const ORDER = -2

type Mark = { Frame: Frame, Tape: ImageLabel, Point: Attachment }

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
	new.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	new.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	screen = new
	return new
end

local function newPicture(name: Sheet.Name, size: Vector2): ImageLabel
	local picture = Instance.new("ImageLabel")
	picture.Name = name
	picture.AnchorPoint = Vector2.new(0.5, 0.5)
	picture.Position = UDim2.fromScale(0.5, 0.5)
	picture.Size = UDim2.fromOffset(size.X, size.Y)
	picture.BackgroundTransparency = 1
	for property, value in Sheet.show(name) do
		(picture :: any)[property] = value
	end
	return picture
end

local function newMark(point: Attachment): Mark
	local frame = Instance.new("Frame")
	frame.Name = "WorkMark"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	frame.BackgroundTransparency = 1
	frame.Visible = false
	local scale = Instance.new("UIScale")
	scale.Scale = Screen.scale()
	scale.Parent = frame
	local tape = newPicture("TapePad", SIZE)
	tape.ZIndex = 0
	tape.Parent = frame
	local wrench = newPicture("Wrench", WRENCH)
	wrench.Rotation = WRENCH_TURN
	-- Bare steel hardly shows on grey tape.
	wrench.ImageColor3 = Theme.GreyInk
	wrench.Parent = frame
	frame.Parent = getScreen()
	return { Frame = frame, Tape = tape, Point = point }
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
		mark.Tape.ImageColor3 = if place.IsLoose then Theme.Tape else Theme.GreyTape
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
