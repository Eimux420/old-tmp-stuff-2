--!strict

--[[
	Carries the sound of one audio instance on to another.
]]
local function wireTo(from: Instance, to: Instance)
	local wire = Instance.new("Wire")
	wire.SourceInstance = from
	wire.TargetInstance = to
	wire.Parent = from
end

return wireTo
