--!strict

const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The newspaper ad that started it all, cut out and circled with a red pen. A
	player reads it while their farm gets ready. Then they put the paper down.
]]
local Module = {}

export type Spec = {
	IsShown: () -> boolean,
	-- How far the paper is put down, from 0 to 1
	Down: () -> number,
}

const HEADING = "NOTICES"
const TITLE = "FREE FARM"
const WORDS = "Must take the car.\nCar does not run."

--[[
	The size the clipping is drawn for, and that of the ad's words on it. It grows
	with the screen, because it is all there is to see.
]]
Module.Size = Vector2.new(380, 200)
Module.WordsSize = 16

-- The most of the screen it takes, and how far down its middle is
const SHARE = Vector2.new(0.8, 0.62)
const MIDDLE = 0.43
const TURN = -2
const EDGE = 12
const HEADING_TOP, HEADING_HEIGHT, HEADING_SIZE = 14, 20, 14
const AD_TOP, AD_SIZE = 54, Vector2.new(208, 124)
const TITLE_HEIGHT, TITLE_SIZE = 44, 40
const TAPE_SIZE, TAPE_TURN = Vector2.new(92, 26), 5

-- The ads beside it are too small to read: how long each of their lines is, and
-- nothing is a gap between two of them.
const LEFT = { 0.7, 0, 1, 0.94, 1, 0.55, 0, 0.6, 0, 1, 0.9, 0.97, 0.4 }
const RIGHT = { 1, 0.92, 0.35, 0, 0.8, 0, 1, 0.96, 0.9, 1, 0.65, 0, 0.75 }
const COLUMN, LINE, LINE_STEP = 62, 4, 10
const FADED = 0.55

const HEAVY = Font.new(Font.fromEnum(Theme.Print).Family, Enum.FontWeight.Heavy)

--[[
	How large the clipping is on a screen of this size, in pixels for each unit.
]]
function Module.scaleIn(view: Vector2): number
	const most = SHARE * view / Module.Size
	return math.min(most.X, most.Y)
end

local function printed(at: Vector2, size: Vector2, seeThrough: number): Instance
	return create("Frame")({
		Name = "Printed",
		Position = UDim2.fromOffset(at.X, at.Y),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundColor3 = Theme.Ink,
		BackgroundTransparency = seeThrough,
		BorderSizePixel = 0,
	})
end

local function column(lines: { number }, left: number): { Instance }
	local all: { Instance } = {}
	for number, long in lines do
		if long > 0 then
			const at = Vector2.new(left, AD_TOP + (number - 1) * LINE_STEP)
			table.insert(all, printed(at, Vector2.new(long * COLUMN, LINE), FADED))
		end
	end
	return all
end

local function words(text: string, font: Font, size: number): { [string]: unknown }
	return {
		BackgroundTransparency = 1,
		FontFace = font,
		Text = text,
		TextColor3 = Theme.Ink,
		TextSize = size,
	}
end

local function ad(): Instance
	return create("Frame")({
		Name = "Ad",
		Position = UDim2.fromOffset((Module.Size.X - AD_SIZE.X) / 2, AD_TOP),
		Size = UDim2.fromOffset(AD_SIZE.X, AD_SIZE.Y),
		BackgroundTransparency = 1,
		create("UIStroke")({ Color = Theme.Ink, Thickness = 1.5 }),
		create("TextLabel")({
			Name = "Title",
			Position = UDim2.fromOffset(EDGE, EDGE),
			Size = UDim2.new(1, -2 * EDGE, 0, TITLE_HEIGHT),
			TextScaled = true,
			create("UITextSizeConstraint")({ MaxTextSize = TITLE_SIZE }),
			words(TITLE, HEAVY, TITLE_SIZE),
		} :: any),
		create("TextLabel")({
			Name = "Words",
			Position = UDim2.fromOffset(0, EDGE + TITLE_HEIGHT),
			Size = UDim2.new(1, 0, 1, -2 * EDGE - TITLE_HEIGHT),
			words(WORDS, Font.fromEnum(Theme.Print), Module.WordsSize),
		} :: any),
		PenRing.penRing(function()
			return true
		end),
	} :: any)
end

--[[
	A component, for the middle of the dark screen.
]]
function Module.newspaperAd(spec: Spec): Instance
	const wide = Module.Size.X - 2 * EDGE
	return create("Frame")({
		Name = "NewspaperAd",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = function()
			return UDim2.fromScale(0.5, MIDDLE + if Screen.isCalm() then 0 else spec.Down())
		end,
		Size = UDim2.fromOffset(Module.Size.X, Module.Size.Y),
		BackgroundColor3 = Theme.Newsprint,
		BorderSizePixel = 0,
		Rotation = TURN,
		Visible = function()
			return spec.IsShown() and not (Screen.isCalm() and spec.Down() > 0)
		end,
		create("UIScale")({
			Scale = function()
				return Module.scaleIn(Screen.view())
			end,
		}),
		printed(Vector2.new(EDGE, HEADING_TOP - 4), Vector2.new(wide, 3), 0),
		printed(Vector2.new(EDGE, HEADING_TOP + HEADING_HEIGHT + 2), Vector2.new(wide, 1), 0),
		create("TextLabel")({
			Name = "Heading",
			Position = UDim2.fromOffset(0, HEADING_TOP),
			Size = UDim2.new(1, 0, 0, HEADING_HEIGHT),
			words(HEADING, HEAVY, HEADING_SIZE),
		} :: any),
		column(LEFT, EDGE),
		column(RIGHT, Module.Size.X - EDGE - COLUMN),
		ad(),
		create("Frame")({
			Name = "Tape",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(TAPE_SIZE.X, TAPE_SIZE.Y),
			BackgroundTransparency = 1,
			Rotation = TAPE_TURN,
			Tape.tape({
				Kind = function()
					return "Cream" :: Tape.Kind
				end,
			}),
		} :: any),
	} :: any)
end

return Module
