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

	Plain = Enum.Font.BuilderSansMedium,
	Bold = Enum.Font.BuilderSansBold,

	-- In units (Utilities/Screen): the smallest side a finger can hit, and the
	-- room between things and to the edge of the screen.
	Finger = 44,
	Gap = 6,
	Edge = 10,
}
