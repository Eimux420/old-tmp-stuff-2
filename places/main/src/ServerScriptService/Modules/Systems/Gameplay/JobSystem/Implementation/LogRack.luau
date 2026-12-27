--!strict

const Logs =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Logs")

--[[
	The logs that lie on the rack beside Mirja's back door, in layers from the bottom up.
]]
local Module = {}

const COLUMNS, LAYERS = 8, 3
-- More than these are in her shed already.
Module.Most = COLUMNS * LAYERS

--[[
	Where one of them lies, from the middle of the top of the rack's bed. The bed's X goes
	along the wall, and the logs show their ends to whoever stands in front of them.
]]
function Module.placeOf(number: number): CFrame
	local column, layer = (number - 1) % COLUMNS, (number - 1) // COLUMNS
	local across = (column - (COLUMNS - 1) / 2) * Logs.Width
	return CFrame.new(across, (layer + 0.5) * Logs.Width, 0) * CFrame.Angles(0, math.pi / 2, 0)
end

--[[
	Shows so many logs on a rack's bed, up to Most.
]]
function Module.show(bed: BasePart, count: number)
	local shown = math.min(count, Module.Most)
	for number = 1, Module.Most do
		local name = `Log{number}`
		local old = bed:FindFirstChild(name)
		if old and number > shown then
			old:Destroy()
		elseif old == nil and number <= shown then
			local log = Instance.new("Model")
			log.Name = name
			local top = bed.CFrame * CFrame.new(0, bed.Size.Y / 2, 0)
			for _, part in Logs.newBuilder()(log, top * Module.placeOf(number)) do
				part.CanCollide = true
			end
			log.Parent = bed
		end
	end
end

return Module
