--!strict

--[[
	The colours and the font of the season test's screens. A copy of what they
	need from the driving screen, whose own Theme can't be reached from here on
	a player's device: the Module Loader moves the whole folder.
]]
return {
	Plate = Color3.fromRGB(18, 23, 31),
	PlateTransparency = 0.3,
	Button = Color3.fromRGB(44, 54, 70),
	Chosen = Color3.fromRGB(214, 92, 32),
	Text = Color3.new(1, 1, 1),
	QuietText = Color3.fromRGB(196, 206, 220),
	Font = Enum.Font.BuilderSansMedium,
	BoldFont = Enum.Font.BuilderSansBold,
	Corner = UDim.new(0, 10),
}
