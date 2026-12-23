--!strict

--[[
	The smoke of an engine, at the end of its exhaust pipe. It blows to the back of
	the van.
]]
local function newSmoke(exhaust: Instance): ParticleEmitter
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Enabled = false
	smoke.EmissionDirection = Enum.NormalId.Back
	smoke.Speed = NumberRange.new(2, 4)
	smoke.SpreadAngle = Vector2.new(14, 14)
	smoke.Lifetime = NumberRange.new(1.5, 2.6)
	smoke.Acceleration = Vector3.new(0.6, 0.8, 0)
	smoke.RotSpeed = NumberRange.new(-40, 40)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.LightInfluence = 1
	smoke.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 3.2),
	})
	smoke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	smoke.Parent = exhaust
	return smoke
end

return newSmoke
