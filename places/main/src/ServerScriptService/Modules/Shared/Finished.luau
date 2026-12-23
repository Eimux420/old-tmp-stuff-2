--!strict

const Models = require("./Models")

local Module = {}

export type Swap = {
	-- The finished model's name, such as "house"
	Name: string,
	-- Where its zero point goes
	At: CFrame,
	Parent: Instance,
	-- The plain blocks it takes the place of. A Model stands for all in it.
	Blocks: { Instance }?,
	-- The block it moves with, such as a door's leaf. Without one it stands still.
	On: BasePart?,
}

-- What the parts of a finished model are called that glow, such as GlowBulb
const GLOW = "^Glow"
const GLASS = "Glass"
-- The big ones out of wood, wallpaper and snow. Roblox gives a mesh a smooth face,
-- and the lamps of a room would mirror in it as if it were wet.
const MATT: { [string]: boolean? } = {
	Barn = true,
	Bench = true,
	Fence = true,
	Home = true,
	House = true,
	Inside = true,
	Leaf = true,
	Room = true,
	Shop = true,
	Snow = true,
}

local function partsOf(things: { Instance }): { BasePart }
	local parts: { BasePart } = {}
	for _, thing in things do
		if thing:IsA("BasePart") then
			table.insert(parts, thing)
		end
		for _, piece in thing:GetDescendants() do
			if piece:IsA("BasePart") then
				table.insert(parts, piece)
			end
		end
	end
	return parts
end

-- Nobody sees the block any more, and everything else about it stays. It is not
-- made transparent: Roblox's camera behind a player goes through a wall that is.
local function hide(block: BasePart)
	local nothing = Instance.new("SpecialMesh")
	nothing.Name = "Hidden"
	nothing.MeshType = Enum.MeshType.Brick
	nothing.Scale = Vector3.zero
	nothing.Parent = block
	block.CastShadow = false
	for _, words in block:GetChildren() do
		if words:IsA("SurfaceGui") then
			words.Enabled = false
		end
	end
end

-- Where a model's zero point is, seen from its pivot. Roblox turns a mesh half
-- around when it comes in, so only its attachment Mount can say it.
local function zeroOf(model: Model): CFrame
	local mount = model:FindFirstChild("Mount", true)
	if mount and mount:IsA("Attachment") then
		local part = mount.Parent :: BasePart
		return model:GetPivot():ToObjectSpace(part.CFrame * mount.CFrame)
	end
	return CFrame.identity
end

--[[
	Gives a part of a finished model a rough face, if it is one of those that must not
	shine. Its picture stays as it is.
]]
function Module.roughen(part: BasePart)
	if MATT[part.Name] then
		part.Material = Enum.Material.Fabric
	end
end

--[[
	Puts a finished model over the plain blocks it takes the place of, and gives
	it, or nil while its file isn't in the game. Then the blocks stay as they are.

	The blocks are only hidden: players and cars still bump into them, buttons
	and doors still hang on them, and things still lie on them. The model is only
	there to be seen.
]]
function Module.put(what: Swap): Model?
	if not Models:Has(what.Name) then
		return nil
	end
	local model = Models:Get(what.Name, function()
		return Instance.new("Model")
	end)
	model:PivotTo(what.At * zeroOf(model):Inverse())
	-- Every part is held by itself below, so one can also be turned alone.
	for _, joint in model:GetDescendants() do
		if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
			joint:Destroy()
		end
	end
	for _, part in partsOf({ model }) do
		part.CanCollide = false
		part.CanTouch = false
		-- A door would never shut: what is loose in its doorway holds it open.
		part.CanQuery = false
		Module.roughen(part)
		if string.find(part.Name, GLOW) then
			part.Material = Enum.Material.Neon
			part.CastShadow = false
		elseif part.Name == GLASS then
			part.CastShadow = false
		end
		part.Anchored = what.On == nil
		if what.On then
			part.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = what.On
			weld.Part1 = part
			weld.Parent = part
		end
	end
	for _, block in partsOf(what.Blocks or {}) do
		hide(block)
	end
	model.Parent = what.Parent
	return model
end

--[[
	Gives a part of a finished model its colour, for the ones without a picture of
	their own. There may be no model.
]]
function Module.paint(model: Model?, name: string, colour: Color3)
	local part = if model then model:FindFirstChild(name) else nil
	if part and part:IsA("BasePart") then
		part.Color = colour
	end
end

return Module
