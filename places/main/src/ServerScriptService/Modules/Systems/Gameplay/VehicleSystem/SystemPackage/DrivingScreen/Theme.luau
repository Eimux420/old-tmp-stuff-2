--!strict

const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

-- The colours and the font of the driving screen, out of the shared ones.
return {
	Plate = Theme.Panel,
	PlateTransparency = Theme.PanelTransparency,
	Button = Theme.Raised,
	Chosen = Theme.Main,
	Gas = Theme.Green,
	Brake = Theme.TakeBack,
	Text = Theme.Words,
	QuietText = Theme.Quiet,
	Warning = Theme.Amber,
	Font = Theme.Plain,
	BoldFont = Theme.Bold,
	Corner = Theme.Corner,
}
