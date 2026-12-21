--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const Workspace = game:GetService("Workspace")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	Buttons that float over things in the world: a small round one on
	everything in reach, and one with words on the thing the player looks at.
	A finger or the mouse can press any of them; a key or a gamepad button
	uses the one with words.
]]

export type Marker = {
	Key: string, -- stays the same while it is about the same thing
	Place: Attachment | BasePart,
	Text: string,
	Hint: string, -- the key to press, or "" on touch
	Color: Color3,
	IsNear: boolean, -- the one with words
	Tap: () -> (),
}

type Shown = {
	Marker: Marker,
	Pill: TextButton,
	Label: TextLabel,
	Hint: TextLabel,
	Stroke: UIStroke,
}

const RENDER_STEP = "PartMarkers"

const PANEL = Color3.fromRGB(22, 26, 34)
const WORDS = Color3.fromRGB(245, 247, 250)
-- What a finger needs (file 01, section 5.2).
const TOUCH_SIZE = 48
-- How far over the thing the button with words is, in studs.
const LIFT = Vector3.new(0, 1.5, 0)
-- Pixels between a button and the edge of the screen. The top is where
-- Roblox's own buttons are, and the bottom where Drop is.
const EDGE, EDGE_TOP, EDGE_BOTTOM = 12, 66, 72

local Module = {}

const shown: { [string]: Shown } = {}
local gui: ScreenGui? = nil

local function container(): ScreenGui
	local current = gui
	if current then
		return current
	end
	local new = create("ScreenGui")({
		Name = "PartMarkers",
		DisplayOrder = 3,
		-- The space WorldToViewportPoint answers in.
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	gui = new
	return new
end

local function newShown(marker: Marker): Shown
	local label = create("TextLabel")({
		Name = "Words",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		TextColor3 = WORDS,
		LayoutOrder = 2,
	}) :: TextLabel
	local hint = create("TextLabel")({
		Name = "Hint",
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = WORDS,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = PANEL,
		LayoutOrder = 1,
		create("UICorner")({ CornerRadius = UDim.new(0, 6) }),
	}) :: TextLabel
	local stroke = create("UIStroke")({
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = 2,
	}) :: UIStroke
	local inside: { Instance } = {
		label,
		hint,
		stroke,
		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		}),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
		}),
	}
	local new: Shown = {
		Marker = marker,
		Pill = create("TextButton")({
			Name = "Marker",
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(TOUCH_SIZE, TOUCH_SIZE),
			Selectable = false,
			Visible = false,
			inside,
		}) :: TextButton,
		Label = label,
		Hint = hint,
		Stroke = stroke,
	}
	new.Pill.Activated:Connect(function()
		new.Marker.Tap()
	end)
	new.Pill.Parent = container()
	return new
end

local function update(current: Shown, marker: Marker)
	current.Marker = marker
	current.Label.Text = marker.Text
	current.Label.Visible = marker.IsNear
	current.Hint.Text = marker.Hint
	current.Hint.Visible = marker.IsNear and marker.Hint ~= ""
	current.Stroke.Color = marker.Color
	current.Pill.BackgroundColor3 = if marker.IsNear then PANEL else marker.Color
	current.Pill.BackgroundTransparency = if marker.IsNear then 0.15 else 0.55
	current.Pill.ZIndex = if marker.IsNear then 2 else 1
end

-- Follows the things, after the camera has moved.
local function place()
	local camera = Workspace.CurrentCamera
	local size = camera.ViewportSize
	for _, current in shown do
		local thing = current.Marker.Place
		local at = if thing:IsA("Attachment") then thing.WorldPosition else thing.Position
		if current.Marker.IsNear then
			at += LIFT
		end
		local point = camera:WorldToViewportPoint(at)
		local pill = current.Pill
		pill.Visible = point.Z > 0
		if pill.Visible then
			local half = pill.AbsoluteSize.X / 2 + EDGE
			pill.Position = UDim2.fromOffset(
				math.clamp(point.X, math.min(half, size.X / 2), math.max(size.X - half, size.X / 2)),
				math.clamp(point.Y, EDGE_TOP, size.Y - EDGE_BOTTOM - TOUCH_SIZE / 2)
			)
		end
	end
end

--[[
	Shows exactly these markers.
]]
function Module.show(markers: { Marker })
	local wasEmpty = next(shown) == nil
	local wanted: { [string]: boolean } = {}
	for _, marker in markers do
		wanted[marker.Key] = true
		local current = shown[marker.Key] or newShown(marker)
		shown[marker.Key] = current
		update(current, marker)
	end
	for key, current in shown do
		if not wanted[key] then
			current.Pill:Destroy()
			shown[key] = nil
		end
	end
	local isEmpty = next(shown) == nil
	if wasEmpty and not isEmpty then
		RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, place)
	elseif isEmpty and not wasEmpty then
		RunService:UnbindFromRenderStep(RENDER_STEP)
	end
end

return Module
