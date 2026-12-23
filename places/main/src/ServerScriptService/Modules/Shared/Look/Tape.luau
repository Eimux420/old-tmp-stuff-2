--!strict

const Sheet = require("./Sheet")
const SheetLoad = require("./SheetLoad")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A strip of tape as the background of whatever it lies in. The torn ends keep
	their shape, and only the middle grows.
]]
local Module = {}

export type Kind =
	"Cream" -- it tells something, or is what you can do here
	| "Black" -- it lies under a thumb
	| "Red" -- it warns or refuses
	| "Grey" -- it is not possible yet

export type Spec = {
	Kind: () -> Kind,
	-- A piece about as high as it is wide has ends of its own.
	IsSquare: boolean?,
	-- How dark it is, from 0 to 1, such as under a finger
	Dark: (() -> number)?,
	-- How far the yellow pen has filled it from the left, from 0 to 1
	Filled: (() -> number)?,
}

const TAPES: { [Kind]: Color3 } = {
	Cream = Theme.Tape,
	Black = Theme.BlackTape,
	Red = Theme.RedTape,
	Grey = Theme.GreyTape,
}
const WORDS: { [Kind]: Color3 } = {
	Cream = Theme.Ink,
	Black = Theme.Chalk,
	Red = Theme.Chalk,
	Grey = Theme.GreyInk,
}

-- The torn ends and the shadow, in pixels of the sheet
const ENDS, SHADOW = 22, 12
const BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)

-- What the pen has filled, and the tape behind it. Moving it moves the edge.
const FILLING = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Theme.YellowPen),
	ColorSequenceKeypoint.new(0.499, Theme.YellowPen),
	ColorSequenceKeypoint.new(0.501, Theme.Tape),
	ColorSequenceKeypoint.new(1, Theme.Tape),
})

--[[
	The colour of words and icons on this tape.
]]
function Module.wordsOn(kind: Kind): Color3
	return WORDS[kind]
end

-- The pen's yellow from the left
local function filling(filled: () -> number): Instance
	return create("UIGradient")({
		Color = FILLING,
		Enabled = function()
			return filled() > 0
		end,
		Offset = function()
			return Vector2.new(filled() - 0.5, 0)
		end,
	})
end

--[[
	A component. It fills its parent, and its shadow reaches a little further. Until
	the picture has loaded it is a plain strip in the same colour.
]]
function Module.tape(spec: Spec): Instance
	local name = if spec.IsSquare then "TapePad" else "TapeStrip"
	local picture = Sheet.Pictures[name]
	local edge = picture.Edge
	local function filled(): number
		return if spec.Filled then spec.Filled() else 0
	end
	local function colour(): Color3
		-- The gradient brings its own colours.
		local plain = if filled() > 0 then WHITE else TAPES[spec.Kind()]
		return plain:Lerp(BLACK, if spec.Dark then spec.Dark() else 0)
	end
	return create("ImageLabel")({
		Name = "Tape",
		Position = UDim2.fromOffset(-edge, -edge),
		Size = UDim2.new(1, 2 * edge, 1, 2 * edge),
		ZIndex = 0,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(ENDS, SHADOW, picture.Width - ENDS, picture.Height - SHADOW),
		SliceScale = 1 / Sheet.PixelsPerUnit,
		ImageColor3 = colour,
		Sheet.show(name) :: any,
		filling(filled),
		function(): Instance?
			if SheetLoad.isLoaded() then
				return nil
			end
			return create("Frame")({
				Name = "Plain",
				Position = UDim2.fromOffset(edge, edge),
				Size = UDim2.new(1, -2 * edge, 1, -2 * edge),
				BackgroundColor3 = colour,
				BorderSizePixel = 0,
				filling(filled),
			} :: any)
		end,
	} :: any)
end

return Module
