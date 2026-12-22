-- Client, in Play. Run it before you go to the lake and after "Back to the
-- start": both answers have to be the same.
local Lighting = game:GetService("Lighting")
local out = {}
for _, name in
	{
		"ClockTime",
		"GeographicLatitude",
		"Brightness",
		"ExposureCompensation",
		"Ambient",
		"OutdoorAmbient",
		"EnvironmentDiffuseScale",
		"EnvironmentSpecularScale",
		"FogEnd",
		"FogStart",
		"FogColor",
		"ColorShift_Top",
		"ColorShift_Bottom",
		"ShadowSoftness",
		"GlobalShadows",
	}
do
	table.insert(out, `{name} = {(Lighting :: any)[name]}`)
end
for _, child in Lighting:GetChildren() do
	table.insert(out, `child {child.ClassName} {child.Name}`)
end
table.insert(out, `clouds {workspace.Terrain:FindFirstChildOfClass("Clouds")}`)
return table.concat(out, "\n")
