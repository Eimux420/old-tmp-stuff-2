workspace.CurrentCamera.FieldOfView = 38
local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 10.2
Lighting.Brightness = 2.4
Lighting.GeographicLatitude = 30
Lighting.OutdoorAmbient = Color3.fromHex("8C8C8C")
Lighting.Ambient = Color3.fromHex("6E6E6E")
for _, thing in Lighting:GetChildren() do
	if thing:IsA("BloomEffect") or thing:IsA("DepthOfFieldEffect") or thing:IsA("SunRaysEffect") then
		thing.Enabled = false
	end
end
return tostring(Lighting:GetSunDirection())