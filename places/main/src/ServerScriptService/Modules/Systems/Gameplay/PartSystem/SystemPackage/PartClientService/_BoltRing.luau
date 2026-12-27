--!strict

const TweenService = game:GetService("TweenService")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	One bolt's ring on the screen (file 01, section 5.2): 8 dashes on a dark band
	round the bolt, which join up to a line as it gets tight. A tight bolt has no
	ring but a stroke of the yellow pen and a tick. Away from its bolt, or with the
	bolt's size on it, the ring shows a bolt head of its own. It only draws. Targets
	says what it shows and hears its button.
]]
local Module = {}
Module.__index = Module

const HEAD = Color3.fromRGB(196, 201, 210)
const WORDS = Color3.fromRGB(28, 32, 40)
-- What isn't done yet is pale.
const EMPTY = Theme.Chalk:Lerp(Theme.BlackTape, 0.12)

-- Parts of the ring's own size.
const RADIUS = 0.42
const BAND = 0.16
const THICKNESS, EMPTY_THICKNESS = 0.1, 0.07
const HEAD_SIZE = 0.44
const BADGE_SIZE, BADGE_AT = 0.46, UDim2.fromScale(0.88, 0.12)
-- The gap between two dashes of a loose bolt, in degrees. Done ones have none.
const GAP = 17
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
		Band: Frame,
		BandStroke: UIStroke,
		Paint: ImageLabel,
		Badge: Frame,
		BadgeStroke: UIStroke,
		TurnSign: ImageLabel,
		TickSign: ImageLabel,
		Width: number, -- in pixels
		-- Whether it is somewhere else than its bolt
		IsApart: boolean,
		Owner: TextLabel,
		Outline: UIStroke,
		Line: Frame,
		Dot: Frame,
		Level: number,
		Done: number, -- the whole steps that its segments show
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

-- A dash of a loose bolt, or an eighth of the joined line
local function drawSegment(path: Path2D, segment: number, isDone: boolean)
	local gap = if isDone then 0 else GAP
	local start = (segment - 1) * SEGMENT + gap / 2
	drawArc(path, start, start + SEGMENT - gap)
end

local function round(): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0.5, 0) })
end

-- One of the two signs in the small round badge at the corner of a ring
local function newSign(name: Sheet.Name, colour: Color3): ImageLabel
	return create("ImageLabel")({
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
		ImageColor3 = colour,
		BackgroundTransparency = 1,
		Sheet.show(name),
	} :: any) :: ImageLabel
end

function Module.new(rings: GuiObject, lines: GuiObject): BoltRing
	local segments: { Path2D } = {}
	for segment = 1, Bolting.StepsPerBolt do
		local path = create("Path2D")({ Name = `Segment{segment}`, Color3 = EMPTY }) :: Path2D
		drawSegment(path, segment, false)
		segments[segment] = path
	end
	local growing = create("Path2D")({
		Name = "Growing",
		Color3 = Theme.Chalk,
		Visible = false,
		ZIndex = 2,
	}) :: Path2D
	local bandStroke = create("UIStroke")({
		Color = Theme.BlackTape,
		Transparency = 0.15,
	}) :: UIStroke
	local band = create("Frame")({
		Name = "Band",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 0,
		round(),
		bandStroke,
	}) :: Frame
	local paint = create("ImageLabel")({
		Name = "Paint",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 5,
		BackgroundTransparency = 1,
		Sheet.show("PaintMark"),
	} :: any) :: ImageLabel
	local turnSign = newSign("BigTurn", Theme.Chalk)
	local tickSign = newSign("IconTick", Theme.Ink)
	local badgeStroke = create("UIStroke")({ Thickness = 2 }) :: UIStroke
	local badge = create("Frame")({
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = BADGE_AT,
		Size = UDim2.fromScale(BADGE_SIZE, BADGE_SIZE),
		ZIndex = 6,
		round(),
		badgeStroke,
		turnSign,
		tickSign,
	}) :: Frame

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
		Visible = false,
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
		Font = Theme.Hand,
		TextSize = 18,
		TextStrokeTransparency = 0.2,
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
		band,
		paint,
		badge,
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
		BackgroundTransparency = 1,
		Text = "",
		Parent = rings,
		parts,
	}) :: TextButton

	local line = create("Frame")({
		Name = "Line",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme.Chalk,
		BorderSizePixel = 0,
		Visible = false,
		Parent = lines,
	}) :: Frame
	local dot = create("Frame")({
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = Theme.Chalk,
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
		Band = band,
		BandStroke = bandStroke,
		Paint = paint,
		Badge = badge,
		BadgeStroke = badgeStroke,
		TurnSign = turnSign,
		TickSign = tickSign,
		Width = 0,
		IsApart = false,
		Owner = owner,
		Outline = outline,
		Line = line,
		Dot = dot,
		Level = -1,
		Done = -1,
	}, Module)
end

--[[
	Sets how wide the ring is, in pixels.
]]
function Module.Resize(self: BoltRing, width: number)
	self.Width = width
	self.Button.Size = UDim2.fromOffset(width, width)
	-- A stroke lies half outside, and the band is as wide as the line's way.
	local across = width * (2 * RADIUS - BAND)
	self.Band.Size = UDim2.fromOffset(across, across)
	self.BandStroke.Thickness = width * BAND
	self.Growing.Thickness = width * THICKNESS
	-- The next Show draws the segments in the new width.
	self.Level, self.Done = -1, -1
end

local function showHead(self: BoltRing)
	self.Head.Visible = self.IsApart or self.Size.Text ~= ""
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
	if isApart ~= self.IsApart then
		self.IsApart = isApart
		showHead(self)
	end
	if isApart then
		local middle = (bolt + place) / 2
		self.Line.Position = UDim2.fromOffset(middle.X, middle.Y)
		self.Line.Size = UDim2.fromOffset(way.Magnitude, 2)
		self.Line.Rotation = math.deg(math.atan2(way.Y, way.X))
		self.Dot.Position = UDim2.fromOffset(bolt.X, bolt.Y)
	end
end

-- Draws the ring for this many whole steps, or the yellow pen for all of them.
local function showDone(self: BoltRing, done: number)
	local isTight = done >= Bolting.StepsPerBolt
	for segment, path in self.Segments do
		local isDone = segment <= done
		drawSegment(path, segment, isDone)
		path.Thickness = self.Width * (if isDone then THICKNESS else EMPTY_THICKNESS)
		path.Color3 = if isDone then Theme.Chalk else EMPTY
		path.Visible = not isTight
	end
	self.Band.Visible = not isTight
	self.Paint.Visible = isTight
	self.Badge.BackgroundColor3 = if isTight then Theme.YellowPen else Theme.BlackTape
	self.BadgeStroke.Color = if isTight then Theme.Page else Theme.Chalk
	self.TurnSign.Visible = not isTight
	self.TickSign.Visible = isTight
	self.Size.Visible = not isTight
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
	if done ~= self.Done then
		self.Done = done
		showDone(self, done)
	end
	local isGrowing = part > 0.02 and done < Bolting.StepsPerBolt
	self.Growing.Visible = isGrowing
	if isGrowing then
		local start = done * SEGMENT
		drawArc(self.Growing, start, start + SEGMENT * part)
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
	showHead(self)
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
