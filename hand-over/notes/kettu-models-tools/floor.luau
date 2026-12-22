-- The photo car's floor may not reach the wheels (they start at x 2.067).
local changed = 0
for _, block in workspace.Grey:GetChildren() do
	local low, high = block.Position - block.Size / 2, block.Position + block.Size / 2
	if math.abs(low.Y - 1.2) < 0.01 and block.Size.X > 4.9 then
		block.Size = Vector3.new(3.2, 0.1, block.Size.Z)
		changed += 1
		local front = block:Clone()
		front.Size = Vector3.new(4.9, 0.1, 1.0)
		front.Position = Vector3.new(0, 1.25, -6.12)
		front.Parent = workspace.Grey
	elseif math.abs(low.Y - 0.86) < 0.01 and block.Size.X > 4.7 then
		block.Size = Vector3.new(4.6, 0.1, 5.0)
		block.Position = Vector3.new(0, 0.91, 0.4)
		changed += 1
	end
end
local out = { "changed " .. changed }
local door = workspace.Car.door_l
for _, thing in door:GetDescendants() do
	table.insert(out, thing.ClassName .. " " .. thing.Name)
end
return table.concat(out, "; ")