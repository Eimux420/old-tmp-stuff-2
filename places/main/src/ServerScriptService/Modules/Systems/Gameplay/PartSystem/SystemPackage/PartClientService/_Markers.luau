--!strict

const RunService = game:GetService("RunService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const KeyHint = require("./_KeyHint")
const Palette = require("./_Palette")
const Screen = require("./_Screen")

const create, source = Vide.create, Vide.source

--[[
	Buttons that float over things in the world: a small round one on
	everything in reach, and one with words on the thing the player looks at.
	A finger or the mouse can press any of them; a key or a gamepad button
	uses the one with words. A place that turns a part down has an X on it.
]]
local Module = {}

export type Marker = {
	Key: string, -- stays the same while it is about the same thing
	Place: Attachment | BasePart,
	Text: string,
	Look: Palette.Look,
	IsNear: boolean, -- the one with words
	Tap: () -> (),
}

type Shown = {
	Marker: Vide.Source<Marker>,
	Pill: TextButton,
	Cross: Frame?,
	Destroy: () -> (),
}

const RENDER_STEP = "PartMarkers"
const USE_KEYS: KeyHint.Keys = { Key = Enum.KeyCode.E, PadKey = Enum.KeyCode.ButtonX }

const CROSS_SIZE = 84
-- How far over the thing the button with words is, in studs.
const LIFT = Vector3.new(0, 1.5, 0)

const shown: { [string]: Shown? } = {}
local gui: ScreenGui? = nil

-- Two crossed bars on wider dark ones, so the X shows on any paint. Roblox's
-- fonts have no sign for it.
local function newCross(colour: Color3): Frame
	local looks = {
		{ Colour = Palette.Panel, Width = 0.32 },
		{ Colour = colour, Width = 0.18 },
	}
	local bars: { Instance } = {}
	for layer, look in looks do
		for _, turn in { -45, 45 } do
			table.insert(
				bars,
				create("Frame")({
					Name = "Bar",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.86 + look.Width, look.Width),
					Rotation = turn,
					BackgroundColor3 = look.Colour,
					ZIndex = layer,
				})
			)
		end
	end
	return create("Frame")({
		Name = "Cross",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(CROSS_SIZE, CROSS_SIZE),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
		bars,
	}) :: Frame
end

local function newPill(marker: Vide.Source<Marker>): TextButton
	local function isNear(): boolean
		return marker().IsNear
	end
	-- Nothing to press on a place that only says why not.
	local function hasUse(): boolean
		local look = marker().Look
		return isNear() and (look == "Action" or look == "Fits")
	end
	return create("TextButton")({
		Name = "Marker",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = function()
			return UDim2.fromOffset(Screen.buttonHeight(), Screen.buttonHeight())
		end,
		AutoButtonColor = true,
		BackgroundColor3 = function()
			return if isNear() then Palette.Panel else Palette.Looks[marker().Look]
		end,
		BackgroundTransparency = function()
			return Screen.seeThrough(if isNear() then 0.15 else 0.55)
		end,
		Selectable = false,
		Visible = false,
		ZIndex = function()
			return if isNear() then 2 else 1
		end,
		Activated = function()
			marker().Tap()
		end,
		KeyHint.keyHint(USE_KEYS, hasUse),
		create("TextLabel")({
			Name = "Words",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
			Font = Palette.Bold,
			TextSize = 17,
			TextColor3 = Palette.Words,
			Text = function()
				return marker().Text
			end,
			Visible = isNear,
		}),
		create("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 2,
			Color = function()
				return Palette.Looks[marker().Look]
			end,
		}),
		create("UIScale")({ Scale = Screen.scale }),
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
		Parent = gui,
	} :: any) :: TextButton
end

local function newShown(marker: Marker): Shown
	local current = source(marker)
	local destroy, pill = Vide.root(function(): TextButton
		return newPill(current)
	end)
	local cross = if marker.Look == "Refused" then newCross(Palette.Looks[marker.Look]) else nil
	return {
		Marker = current,
		Pill = pill,
		Cross = cross,
		Destroy = function()
			destroy()
			pill:Destroy()
			if cross then
				cross:Destroy()
			end
		end,
	}
end

-- Keeps the middle of something this long between the edges, or in the middle
-- between them where there is no room.
local function keepInside(at: number, low: number, high: number): number
	local middle = (low + high) / 2
	return math.clamp(at, math.min(low, middle), math.max(high, middle))
end

local function placePill(pill: TextButton, point: Vector3)
	pill.Visible = point.Z > 0
	if not pill.Visible then
		return
	end
	local view, half = Screen.view(), pill.AbsoluteSize / 2
	local edge = Screen.Edge * Screen.scale()
	-- Drop and Undo are at the bottom.
	local bottom = 2 * edge + Screen.buttonHeight() * Screen.scale()
	pill.Position = UDim2.fromOffset(
		keepInside(point.X, half.X + edge, view.X - half.X - edge),
		keepInside(point.Y, Screen.topBar() + half.Y + edge, view.Y - half.Y - bottom)
	)
end

-- Follows the things, once the camera has moved.
local function place()
	local camera = workspace.CurrentCamera
	for _, current in shown do
		if current == nil then
			continue
		end
		local marker = current.Marker()
		local thing = marker.Place
		local at = if thing:IsA("Attachment") then thing.WorldPosition else thing.Position
		if current.Cross then
			local middle = camera:WorldToViewportPoint(at)
			current.Cross.Visible = middle.Z > 0
			current.Cross.Position = UDim2.fromOffset(middle.X, middle.Y)
		end
		placePill(
			current.Pill,
			camera:WorldToViewportPoint(if marker.IsNear then at + LIFT else at)
		)
	end
end

--[[
	Makes room for the markers, once, in this PlayerGui.
]]
function Module:SetUp(playerGui: Instance)
	gui = create("ScreenGui")({
		Name = "PartMarkers",
		DisplayOrder = 3,
		ResetOnSpawn = false,
		-- The space WorldToViewportPoint answers in.
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		Parent = playerGui,
	}) :: ScreenGui
end

--[[
	Shows exactly these markers.
]]
function Module:Show(markers: { Marker })
	local wasEmpty = next(shown) == nil
	local wanted: { [string]: boolean? } = {}
	for _, marker in markers do
		wanted[marker.Key] = true
		local current = shown[marker.Key]
		if current then
			current.Marker(marker)
		else
			shown[marker.Key] = newShown(marker)
		end
	end
	for key, current in shown do
		if current and not wanted[key] then
			current.Destroy()
			shown[key] = nil
		end
	end
	local isEmpty = next(shown) == nil
	if wasEmpty and not isEmpty then
		-- Not one of the scheduler's loops: the markers have to follow the
		-- camera within the same frame.
		RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, place)
	elseif isEmpty and not wasEmpty then
		RunService:UnbindFromRenderStep(RENDER_STEP)
	end
end

return Module
