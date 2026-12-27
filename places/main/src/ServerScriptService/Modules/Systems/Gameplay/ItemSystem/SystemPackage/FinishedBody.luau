--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")

--[[
	Puts finished models on a vehicle that is built out of plain blocks, and on
	other things that nobody carries. The plain blocks stay where they are and
	collide as before. They only can't be seen any more.

	While the files are not there, has says no, and the blocks stay in sight.
]]
local Module = {}

const OUT_OF_SIGHT = "OutOfSight"

-- The big ones, which throw the shadow for the whole car
const THROWS_SHADOW: { [string]: boolean? } = {
	BackDoorL = true,
	BackDoorR = true,
	Block = true,
	Church = true,
	House = true,
	JobBoard = true,
	Lamp = true,
	Mailbox = true,
	Shop = true,
	Tower = true,
	Body = true,
	Bonnet = true,
	Door = true,
	DoorL = true,
	DoorR = true,
	Shell = true,
	Stand = true,
	Tyre = true,
	Wood = true,
}

--[[
	Whether every one of these finished models is there.
]]
function Module.has(...: string): boolean
	for _, name in { ... } do
		if not Models:Has(name) then
			return false
		end
	end
	return true
end

--[[
	A new copy of a finished model with its zero point at this place in the
	world. Nothing collides with it and it weighs nothing. Its points are still in
	its PrimaryPart.
]]
function Module.new(name: string, at: CFrame): Model
	local model = Models:Get(name, function(): Model
		error(`there is no finished model {name}`)
	end)
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Anchored = false
			piece.Massless = true
			piece.CanCollide = false
			piece.CanTouch = false
			piece.CanQuery = false
			piece.CastShadow = THROWS_SHADOW[piece.Name] == true
			Finished.roughen(piece)
		end
	end
	local root = model.PrimaryPart
	local mount = if root then root:FindFirstChild("Mount") else nil
	assert(root and mount and mount:IsA("Attachment"), `the model {name} needs a Mount`)
	-- A piece that came turned round looks the wrong way itself. Mount doesn't.
	model:PivotTo(at * mount.CFrame:Inverse() * root.PivotOffset)
	return model
end

--[[
	Where a point of a finished model is in the world. Its +Z looks out along the
	line that the thing there turns on or slides along.
]]
function Module.pointOf(model: Model, name: string): CFrame
	local root = model.PrimaryPart :: BasePart
	local point = root:FindFirstChild(name)
	assert(point and point:IsA("Attachment"), `the model {model.Name} needs a point {name}`)
	return point.WorldCFrame * CFrame.Angles(0, math.pi, 0)
end

--[[
	Holds a finished model fast to a part, where the model is now. Its points go,
	or somebody who looks for a point of the vehicle would find them too.
]]
function Module.join(model: Model, to: BasePart, parent: Instance)
	local root = model.PrimaryPart :: BasePart
	for _, point in model:GetDescendants() do
		if point:IsA("Attachment") then
			point:Destroy()
		end
	end
	local weld = Instance.new("WeldConstraint")
	weld.Name = "BodyWeld"
	weld.Part0 = to
	weld.Part1 = root
	weld.Parent = root
	model.Parent = parent
end

--[[
	Takes one mesh out of a finished model, so it can move on its own.
]]
function Module.free(model: Model, name: string): BasePart
	local piece = model:FindFirstChild(name)
	assert(piece and piece:IsA("BasePart"), `the model {model.Name} needs a {name}`)
	for _, weld in model:GetDescendants() do
		if weld:IsA("WeldConstraint") and (weld.Part0 == piece or weld.Part1 == piece) then
			weld:Destroy()
		end
	end
	piece.Parent = nil
	return piece
end

--[[
	The same for something that stands still, such as a house. Its points go too.
]]
function Module.stand(name: string, at: CFrame, parent: Instance): Model
	local model = Module.new(name, at)
	for _, thing in model:GetDescendants() do
		if thing:IsA("BasePart") then
			thing.Anchored = true
		elseif thing:IsA("Attachment") then
			thing:Destroy()
		end
	end
	model.Parent = parent
	return model
end

--[[
	Takes plain blocks of a building out of sight. Players bump into them as
	before, and so does Roblox's camera, which looks through everything that is
	transparent. So a block stays as solid as it was, and a mesh of no size is drawn
	in its place.
]]
function Module.cover(blocks: { any })
	for _, block in blocks do
		if
			not block:IsA("BasePart")
			or block.Transparency >= 1
			or block:FindFirstChild(OUT_OF_SIGHT)
		then
			continue
		end
		block.CastShadow = false
		for _, thing in block:GetChildren() do
			if thing:IsA("SurfaceGui") then
				thing:Destroy()
			end
		end
		if block:IsA("Part") then
			local nothing = Instance.new("SpecialMesh")
			nothing.Name = OUT_OF_SIGHT
			nothing.MeshType = Enum.MeshType.Brick
			nothing.Scale = Vector3.zero
			nothing.Parent = block
		else
			block.Transparency = 1
		end
	end
end

--[[
	Makes plain blocks invisible. They still collide.
]]
function Module.hide(blocks: { any })
	for _, block in blocks do
		if block:IsA("BasePart") then
			block.Transparency = 1
			block.CastShadow = false
		end
	end
end

return Module
