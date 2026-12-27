--!strict

const TextService = game:GetService("TextService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Motion = require("./Motion")
const PenArrow = require("./PenArrow")
const PenRing = require("./PenRing")
const PointerPlace = require("./PointerPlace")
const Tape = require("./Tape")
const Theme = require("../Theme")

const create, source = Vide.create, Vide.source

--[[
	A strip of cream tape that tells a new player what something on the screen is for,
	with a red arrow to it and a red ring around it. It takes no taps. Without room for
	the words the ring alone still says which thing it is.
]]
local Module = {}

-- At most four words, and a line below them of at most 24 letters
export type Words = { Head: string, More: string }

export type Spec = {
	Words: () -> Words,
	-- Where the thing is, in pixels of the ScreenGui, or nil while nobody sees it
	Thing: () -> Rect?,
	-- What the tape must not lie on
	Taken: () -> { Rect },
	-- How far outside the thing its ring is, across and down in units, or nil for a thing
	-- without one
	Ring: () -> Vector2?,
}

-- In units
const HEAD, MORE = 20, 19
const HEAD_HEIGHT, MORE_HEIGHT, ABOVE = 24, 20, 7
-- Room for the torn ends
const SIDE = 20
const HEIGHT = HEAD_HEIGHT + MORE_HEIGHT + 2 * ABOVE
const ARROW = 46
const TURN = -1.5
-- From the ends of the arrow to the tape, and to the ring
const OFF_TAPE, OFF_RING = 4, 9
const NO_LIMIT = Vector2.new(10000, 100)

local function widthOf(words: Words): number
	local head = TextService:GetTextSize(words.Head, HEAD, Theme.Marker, NO_LIMIT)
	local more = TextService:GetTextSize(words.More, MORE, Theme.Hand, NO_LIMIT)
	return math.max(head.X, more.X) + 2 * SIDE
end

local function line(name: string, font: Enum.Font, size: number, at: number, height: number)
	return {
		Name = name,
		Position = UDim2.fromOffset(0, at),
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		Font = font,
		TextColor3 = Theme.Ink,
		TextSize = size,
	} :: { [any]: any }
end

local function tape(spec: Spec, width: () -> number, isShown: () -> boolean): Instance
	const scale = Instance.new("UIScale")
	const head = line("Head", Theme.Marker, HEAD, ABOVE, HEAD_HEIGHT)
	head.Text = function()
		return spec.Words().Head
	end
	const more = line("More", Theme.Hand, MORE, ABOVE + HEAD_HEIGHT, MORE_HEIGHT)
	more.Text = function()
		return spec.Words().More
	end
	const strip = create("Frame")({
		Name = "Tape",
		Size = function()
			return UDim2.fromOffset(width(), HEIGHT)
		end,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		scale :: Instance,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
		}),
		create("TextLabel")(head :: any),
		create("TextLabel")(more :: any),
	} :: any) :: Frame
	-- Other words are news.
	Vide.effect(function()
		if isShown() and spec.Words().Head ~= "" then
			Vide.untrack(function()
				Motion.pressOn(strip, scale, TURN)
			end)
		end
	end)
	return strip
end

--[[
	A component, for a ScreenGui of its own. It fills it.
]]
function Module.pointer(spec: Spec): Instance
	const room = source(Vector2.zero)
	const width = Vide.derive(function()
		return widthOf(spec.Words())
	end)
	-- The thing with the room for its ring
	const around = Vide.derive(function(): Rect?
		local thing = spec.Thing()
		local more = (spec.Ring() or Vector2.zero) * Screen.scale()
		return if thing then Rect.new(thing.Min - more, thing.Max + more) else nil
	end)
	local side: PointerPlace.Side? = nil
	const place = Vide.derive(function(): PointerPlace.Place?
		local thing, scale = around(), Screen.scale()
		local found: PointerPlace.Place? = nil
		if thing then
			local edge = Vector2.one * Theme.Edge * scale
			found = PointerPlace.find({
				Thing = thing,
				Size = Vector2.new(width(), HEIGHT) * scale,
				Arrow = ARROW * scale,
				Room = Rect.new(edge, (room() - edge):Max(edge)),
				Taken = spec.Taken(),
				Side = side,
			})
		end
		side = if found then found.Side else nil
		return found
	end)
	const isShown = Vide.derive(function()
		return place() ~= nil
	end)
	-- An end of the arrow, moved a little towards the other one
	local function arrowEnd(isTip: boolean): () -> Vector2
		return function()
			local now = place()
			if now == nil then
				return if isTip then Vector2.one else Vector2.zero
			end
			local way = (now.To - now.From).Unit * Screen.scale()
			return if isTip then now.To - way * OFF_RING else now.From + way * OFF_TAPE
		end
	end
	const ring = create("Frame")({
		Name = "Around",
		Position = function()
			local spot = around()
			return if spot then UDim2.fromOffset(spot.Min.X, spot.Min.Y) else UDim2.new()
		end,
		Size = function()
			local spot = around()
			return if spot then UDim2.fromOffset(spot.Width, spot.Height) else UDim2.new()
		end,
		BackgroundTransparency = 1,
		Visible = function()
			return around() ~= nil
		end,
		PenRing.penRing(function()
			return spec.Ring() ~= nil
		end),
	} :: any)
	const drawn = create("Frame")({
		Name = "Drawn",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = isShown,
		create("Frame")({
			Name = "Beside",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = function()
				local now = place()
				return if now then UDim2.fromOffset(now.Middle.X, now.Middle.Y) else UDim2.new()
			end,
			BackgroundTransparency = 1,
			create("UIScale")({ Scale = Screen.scale }),
			tape(spec, width, isShown),
		} :: any),
		PenArrow.penArrow(arrowEnd(false), arrowEnd(true)),
	} :: any)
	return create("Frame")({
		Name = "Pointer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Vide.changed("AbsoluteSize", function(size: Vector2)
			room(size)
		end),
		ring,
		drawn,
	} :: any)
end

return Module
