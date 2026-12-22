for _, name in { "door_l", "door_r", "bonnet" } do
	local model = workspace.Car[name]
	model:PivotTo(CFrame.new(model.PrimaryPart.Mount.WorldPosition))
end
return "closed"