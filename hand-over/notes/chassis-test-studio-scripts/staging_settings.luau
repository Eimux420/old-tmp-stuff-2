-- Edit. The settings that a `rojo build` of main has and a new Baseplate has not, and the windscreen's material.
workspace.StreamingEnabled = false
local Lighting = game:GetService("Lighting")
Lighting:ClearAllChildren()
Lighting.Brightness = 1.98
Lighting.Ambient = Color3.new(0.5, 0.5, 0.5)
Lighting.OutdoorAmbient = Color3.new(0.5, 0.5, 0.5)
Lighting.TimeOfDay = "14:00:00"
Lighting.GlobalShadows = false
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0
pcall(function() Lighting.LightingStyle = Enum.LightingStyle.Soft end)
local StarterPlayer = game:GetService("StarterPlayer")
StarterPlayer.CharacterUseJumpPower = true
StarterPlayer.CharacterJumpPower = 50
StarterPlayer.CameraMaxZoomDistance = 400
local source = game.ServerScriptService.Modules.Systems.Gameplay.VehicleSystem.Implementation.buildStandInKettu.Source
return `streaming {workspace.StreamingEnabled}, technology {pcall(function() return Lighting.Technology end)}, style {Lighting.LightingStyle}, jump power {StarterPlayer.CharacterUseJumpPower}, windscreen still in Glass: {string.find(source, "Material.Glass", 1, true) ~= nil}, coder {game.ServerStorage:GetAttribute("Coder")}`
