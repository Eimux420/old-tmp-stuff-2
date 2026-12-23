--!strict

const Players = game:GetService("Players")

const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

const WaitingWork = require("./_WaitingWork")

--[[
	The small wrench over each place where work waits. It is yellow where bolts
	are loose, and grey where a part is missing.
]]
local Module = {}

const SIZE = 30
-- Studs over the place, so it does not cover the part.
const LIFT = 1.3

type Mark = { Gui: BillboardGui, Ring: UIStroke }

local marks: { [string]: Mark? } = {}

local function newMark(point: Attachment): Mark
	local gui = Instance.new("BillboardGui")
	gui.Name = "WorkMark"
	gui.Adornee = point
	gui.AlwaysOnTop = true
	gui.ResetOnSpawn = false
	gui.Size = UDim2.fromOffset(SIZE, SIZE)
	gui.StudsOffsetWorldSpace = Vector3.new(0, LIFT, 0)
	local label = Instance.new("TextLabel")
	-- Leaves room for the ring round it
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.new(1, -4, 1, -4)
	label.BackgroundColor3 = Theme.Panel
	label.BackgroundTransparency = Theme.PanelTransparency
	label.Text = "🔧"
	label.TextSize = 15
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = label
	local ring = Instance.new("UIStroke")
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring.Thickness = 2
	ring.Parent = label
	gui.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	return { Gui = gui, Ring = ring }
end

--[[
	Shows marks on these places, and on no others.
]]
function Module:Show(places: { WaitingWork.Place })
	local present: { [string]: boolean? } = {}
	for _, place in places do
		present[place.Key] = true
		local mark = marks[place.Key]
		if mark == nil or mark.Gui.Adornee ~= place.Point then
			if mark then
				mark.Gui:Destroy()
			end
			mark = newMark(place.Point)
			marks[place.Key] = mark
		end
		(mark :: Mark).Ring.Color = if place.IsLoose then Theme.Yellow else Theme.Quiet
	end
	for key, mark in marks do
		if mark and not present[key] then
			mark.Gui:Destroy()
			marks[key] = nil
		end
	end
end

return Module
