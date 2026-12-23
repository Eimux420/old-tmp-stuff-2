--!strict

const TweenService = game:GetService("TweenService")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	One bolt's ring on the screen (file 01, section 5.2): 8 segments round a
	bolt head that turns with them. It only draws. Targets says what it shows
	and hears its button.
]]
local Module = {}
Module.__index = Module

const EMPTY = Color3.fromRGB(98, 104, 116)
const HEAD = Color3.fromRGB(196, 201, 210)
const WORDS = Color3.fromRGB(28, 32, 40)
const LINE = Color3.fromRGB(240, 244, 250)

-- Parts of the ring's own size.
const RADIUS = 0.41
const THICKNESS = 0.12
const HEAD_SIZE = 0.44
-- The gap between two segments, in degrees.
const GAP = 9
const SEGMENT = 360 / Bolting.StepsPerBolt
-- A hexagon's side, for a hexagon that is 1 wide between two flat sides.
const HEX_SIDE = 1 / math.sqrt(3)

const KICK = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true)
const GROW = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

export type BoltRing = typeof(setmetatable(
	{} :: {
		Button: TextButton,
		Segments: { Path2D },
		Growing: Path2D, -- the segment that is being turned
		Head: Frame,
		Scale: UIScale, -- grows while the ring is held
		KickScale: UIScale,
		Size: TextLabel,
		Owner: TextLabel,
		Outline: UIStroke,
		Line: Frame,
		Dot: Frame,
		Level: number,
	},
	Module
))

-- One curved stroke along the ring, clockwise, in degrees from the top. One
-- piece of curve is exact enough for an eighth of a circle.
local function drawArc(path: Path2D, from: number, to: number)
	local a, b = math.rad(from), math.rad(to)
	local reach = 4 / 3 * math.tan((b - a) / 4) * RADIUS
	local function at(angle: number, tangent: number): (UDim2, UDim2)
		return UDim2.fromScale(0.5 + RADIUS * math.sin(angle), 0.5 - RADIUS * math.cos(angle)),
			UDim2.fromScale(tangent * math.cos(angle), tangent * math.sin(angle))
	end
	local first, firstOut = at(a, reach)
	local last, lastIn = at(b, -reach)
	path:SetControlPoints({
		Path2DControlPoint.new(first, UDim2.new(), firstOut),
		Path2DControlPoint.new(last, lastIn, UDim2.new()),
	})
end

local function segmentStart(segment: number): number
	return (segment - 1) * SEGMENT + GAP / 2
end

local function round(): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0.5, 0) })
end

function Module.new(rings: GuiObject, lines: GuiObject): BoltRing
	local segments: { Path2D } = {}
	for segment = 1, Bolting.StepsPerBolt do
		local path = create("Path2D")({ Name = `Segment{segment}`, Color3 = EMPTY }) :: Path2D
		drawArc(path, segmentStart(segment), segmentStart(segment) + SEGMENT - GAP)
		segments[segment] = path
	end
	local growing = create("Path2D")({ Name = "Growing", Visible = false, ZIndex = 2 }) :: Path2D

	local bars = {}
	for turn = 0, 2 do
		table.insert(
			bars,
			create("Frame")({
				Name = "Side",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, HEX_SIDE),
				Rotation = turn * 60,
				BackgroundColor3 = HEAD,
				BorderSizePixel = 0,
			})
		)
	end
	local head = create("Frame")({
		Name = "Head",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(HEAD_SIZE, HEAD_SIZE),
		BackgroundTransparency = 1,
		ZIndex = 3,
		bars,
	}) :: Frame
	local size = create("TextLabel")({
		Name = "Size",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.3, 0.3),
		BackgroundTransparency = 1,
		Font = Theme.Bold,
		Text = "",
		TextColor3 = WORDS,
		TextScaled = true,
		ZIndex = 4,
	}) :: TextLabel
	local owner = create("TextLabel")({
		Name = "Owner",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 1.02),
		Size = UDim2.new(2, 0, 0, 18),
		BackgroundTransparency = 1,
		Font = Theme.Bold,
		TextSize = 14,
		TextStrokeTransparency = 0.4,
		Text = "",
		ZIndex = 4,
	}) :: TextLabel
	local outline = create("UIStroke")({
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = 3,
		Enabled = false,
	}) :: UIStroke
	local scale = create("UIScale")({}) :: UIScale
	local kickScale = create("UIScale")({}) :: UIScale

	local dial: { Instance } = {
		kickScale,
		growing,
		head,
		size,
	}
	for _, segment in segments do
		table.insert(dial, segment)
	end
	local parts: { Instance } = {
		round(),
		outline,
		scale,
		owner,
		create("Frame")({
			Name = "Dial",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			dial,
		}),
	}
	local button = create("TextButton")({
		Name = "Ring",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = Screen.seeThrough(0.25),
		Text = "",
		Parent = rings,
		parts,
	}) :: TextButton

	local line = create("Frame")({
		Name = "Line",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = LINE,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Visible = false,
		Parent = lines,
	}) :: Frame
	local dot = create("Frame")({
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = LINE,
		Visible = false,
		Parent = lines,
		round(),
	}) :: Frame

	return setmetatable({
		Button = button,
		Segments = segments,
		Growing = growing,
		Head = head,
		Scale = scale,
		KickScale = kickScale,
		Size = size,
		Owner = owner,
		Outline = outline,
		Line = line,
		Dot = dot,
		Level = -1,
	}, Module)
end

--[[
	Sets how wide the ring is, in pixels.
]]
function Module.Resize(self: BoltRing, width: number)
	self.Button.Size = UDim2.fromOffset(width, width)
	for _, segment in self.Segments do
		segment.Thickness = width * THICKNESS
	end
	self.Growing.Thickness = width * THICKNESS
end

--[[
	Puts the ring in its place, with a thin line to its bolt when that is
	somewhere else.
]]
function Module.Place(self: BoltRing, place: Vector2, bolt: Vector2, width: number)
	self.Button.Position = UDim2.fromOffset(place.X, place.Y)
	local way = bolt - place
	local isApart = way.Magnitude > width * 0.12
	self.Line.Visible = isApart
	self.Dot.Visible = isApart
	if isApart then
		local middle = (bolt + place) / 2
		self.Line.Position = UDim2.fromOffset(middle.X, middle.Y)
		self.Line.Size = UDim2.fromOffset(way.Magnitude, 2)
		self.Line.Rotation = math.deg(math.atan2(way.Y, way.X))
		self.Dot.Position = UDim2.fromOffset(bolt.X, bolt.Y)
	end
end

--[[
	Shows how far the bolt is, from 0 to 8, parts of a step included. headLevel
	is how far its head looks turned.
]]
function Module.Show(self: BoltRing, level: number, headLevel: number)
	if level == self.Level then
		return
	end
	self.Level = level
	local done = math.floor(level + 1e-6)
	local part = level - done
	local colour = if done >= Bolting.StepsPerBolt then Theme.Green else Theme.Yellow
	for segment, path in self.Segments do
		path.Color3 = if segment <= done then colour else EMPTY
	end
	local isGrowing = part > 0.02 and done < Bolting.StepsPerBolt
	self.Growing.Visible = isGrowing
	if isGrowing then
		local start = segmentStart(done + 1)
		self.Growing.Color3 = Theme.Yellow
		drawArc(self.Growing, start, start + (SEGMENT - GAP) * part)
	end
	self.Head.Rotation = headLevel * SEGMENT
end

-- A short jump, on every click of the ratchet.
function Module.Kick(self: BoltRing)
	if Screen.isCalm() then
		return
	end
	self.KickScale.Scale = 1
	TweenService:Create(self.KickScale, KICK, { Scale = 1.14 }):Play()
end

--[[
	Makes the ring this many times bigger while it is held, over the others.
]]
function Module.Hold(self: BoltRing, scale: number)
	self.Button.ZIndex = if scale > 1 then 2 else 1
	if Screen.isCalm() then
		self.Scale.Scale = scale
	else
		TweenService:Create(self.Scale, GROW, { Scale = scale }):Play()
	end
end

--[[
	Shows the bolt's size in mm on its head, or nothing.
]]
function Module.ShowSize(self: BoltRing, size: number?)
	self.Size.Text = if size then tostring(size) else ""
end

--[[
	Shows whose hands are on the bolt, in their colour, or nobody's.
]]
function Module.ShowOwner(self: BoltRing, name: string?, colour: Color3?)
	local isOwned = name ~= nil and colour ~= nil
	self.Outline.Enabled = isOwned
	self.Owner.Text = name or ""
	if colour then
		self.Outline.Color = colour
		self.Owner.TextColor3 = colour
	end
end

function Module.Destroy(self: BoltRing)
	self.Button:Destroy()
	self.Line:Destroy()
	self.Dot:Destroy()
end

return Module
