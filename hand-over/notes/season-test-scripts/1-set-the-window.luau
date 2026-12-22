-- Edit, in your own new Baseplate, with Rojo connected. Sets what Rojo doesn't,
-- the way Cold Start Staging has it.
game:GetService("ServerStorage"):SetAttribute("Coder", "season-test")
workspace.StreamingEnabled = false -- true for the online phone test
workspace.Terrain.Decoration = false
for _, child in game:GetService("Lighting"):GetChildren() do
	if child:IsA("Sky") then
		child:Destroy()
	end
end
return `streaming {workspace.StreamingEnabled}, blades of grass {workspace.Terrain.Decoration}`
