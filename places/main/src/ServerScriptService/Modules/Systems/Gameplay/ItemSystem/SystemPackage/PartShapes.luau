--!strict

const Models = require("@game/ServerScriptService/Modules/Shared/Models")

--[[
	Which finished model a part has. Most have the one with the name of their part
	type. Roblox can't mirror a mesh, so what looks different on the left and on
	the right of the car has a model for each side.

	There may be none yet. Then ItemModels builds the part out of plain blocks.
]]
local Module = {}

type Pair = {
	-- For a loose one too, which has no side
	Left: string,
	Right: string,
	-- The slots on the right. Every other place has Left.
	RightSlot: string,
}

const PAIRS: { [string]: Pair? } = {
	corner_front = { Left = "corner_front_l", Right = "corner_front_r", RightSlot = "corner_fr" },
	door = { Left = "door_l", Right = "door_r", RightSlot = "door_r" },
	seat_front = { Left = "seat_front", Right = "seat_front_r", RightSlot = "seat_p" },
}

-- A slot on the left of the car is turned round, so that +X looks out of the car
-- there too. These models look the way the car does.
const TURNED: { [string]: boolean? } = { corner_front_l = true }
const HALF_AROUND = CFrame.Angles(0, math.pi, 0)

--[[
	The name of the finished model for a part type in this slot, or for a loose
	one.
]]
function Module.nameOf(partType: string, slotId: string?): string
	local pair = PAIRS[partType]
	if pair == nil then
		return partType
	end
	return if slotId == pair.RightSlot then pair.Right else pair.Left
end

--[[
	Whether the finished model with this name is there.
]]
function Module.has(name: string): boolean
	return Models:Has(name)
end

--[[
	A new copy of the finished model for this slot, or nil while there is none.
	Its Mount fits the slots of the cars in this game.
]]
function Module.get(partType: string, slotId: string?): Model?
	local name = Module.nameOf(partType, slotId)
	if not Models:Has(name) then
		return nil
	end
	local model = Models:Get(name, function(): Model
		error(`the finished model {name} is gone`)
	end)
	local mount = if model.PrimaryPart then model.PrimaryPart:FindFirstChild("Mount") else nil
	if mount and mount:IsA("Attachment") and TURNED[name] then
		mount.CFrame *= HALF_AROUND
	end
	return model
end

return Module
