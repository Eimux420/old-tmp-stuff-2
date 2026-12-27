--!strict

--[[
	The colours, fonts and smallest sizes of everything we draw on the screen.
	Words or a shape say it too wherever a colour means something, because not
	everybody sees the difference.
]]
return {
	-- Backgrounds: a panel, what stands on it, and that while it is pressed.
	Panel = Color3.fromRGB(18, 22, 30),
	PanelTransparency = 0.3,
	Raised = Color3.fromRGB(44, 51, 66),
	Pressed = Color3.fromRGB(70, 80, 102),
	Corner = UDim.new(0, 10),

	Words = Color3.fromRGB(245, 247, 250),
	-- For what is less important, or not possible yet.
	Quiet = Color3.fromRGB(184, 192, 206),
	-- On Amber, Yellow and Green.
	DarkWords = Color3.fromRGB(24, 20, 12),

	-- Good or tight, halfway, look out, and bad or refused.
	Green = Color3.fromRGB(102, 214, 124),
	Yellow = Color3.fromRGB(255, 212, 74),
	Amber = Color3.fromRGB(255, 188, 66),
	Red = Color3.fromRGB(250, 104, 90),

	-- The background of the button to press, and of the one that takes back.
	-- Both carry Words.
	Main = Color3.fromRGB(62, 124, 222),
	TakeBack = Color3.fromRGB(206, 66, 56),

	-- Tape and marker pen, the look that takes the place of all of the above, one
	-- screen after the other (docs/specs/ui-look.md). Cream tape tells something or
	-- is what you can do here, black tape lies under the thumbs, red tape warns, and
	-- grey tape is not possible yet.
	Tape = Color3.fromRGB(236, 221, 174),
	BlackTape = Color3.fromRGB(38, 40, 44),
	RedTape = Color3.fromRGB(163, 42, 29),
	GreyTape = Color3.fromRGB(191, 186, 173),
	-- The words on cream, on black and red, and on grey tape.
	Ink = Color3.fromRGB(27, 24, 19),
	Chalk = Color3.fromRGB(251, 244, 220),
	GreyInk = Color3.fromRGB(43, 39, 29),
	-- Halvor's notepad and the words on it, and the envelope with money.
	Page = Color3.fromRGB(251, 247, 232),
	PenBlue = Color3.fromRGB(28, 44, 88),
	Envelope = Color3.fromRGB(200, 160, 106),
	-- A newspaper.
	Newsprint = Color3.fromRGB(214, 208, 190),
	-- Red is around what is picked or on. Yellow marks what is done, and fills a
	-- button that is held.
	RedPen = Color3.fromRGB(208, 48, 31),
	YellowPen = Color3.fromRGB(227, 181, 5),

	-- A few words with the marker pen, and everything longer or smaller.
	Marker = Enum.Font.PermanentMarker,
	Hand = Enum.Font.PatrickHand,
	-- What is printed in a newspaper.
	Print = Enum.Font.Merriweather,

	Plain = Enum.Font.BuilderSansMedium,
	Bold = Enum.Font.BuilderSansBold,

	-- In units (Utilities/Screen): the smallest side a finger can hit, and the
	-- room between things and to the edge of the screen.
	Finger = 44,
	Gap = 6,
	Edge = 10,
	-- How far the thermometer and the bread reach from the left edge on foot,
	-- with the room beside them
	NeedsWidth = 122,
}
