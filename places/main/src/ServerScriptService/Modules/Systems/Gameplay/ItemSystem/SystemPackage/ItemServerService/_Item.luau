--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const ItemSharedService = require("../ItemSharedService")
const Lying = require("./_Lying")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

--[[
	One thing on the server: its record, the model that stands for it, and what
	holds that model in place. It does as it is told. ItemServerService and
	PartServerService decide who may do what.
]]
local Module = {}
Module.__index = Module

-- Where a thing sits in the hands when its model does not say.
const HOLD = CFrame.new(0, -0.2, -2)
-- Where a thing is put down when there is no room in front of the player:
-- behind them, where they came from.
const BEHIND = CFrame.new(0, 0, 3)
-- A thing this far below where it was safe last has fallen off the world.
const LOST_DEPTH = 20
-- The colour of a broken thing, and how much of it shows
const DIRT = Color3.fromRGB(98, 66, 42)
const DIRTY = 0.7
-- What is left of the colours of a picture under rust and dirt
const RUSTY = Color3.new(0.75, 0.5, 0.32)
-- Slower than this, in studs a second, a loose thing lies still.
const STILL = 0.5
-- Faster than this up or down, whoever holds a thing is falling.
const FALLING = 20
-- The most speed a dropped thing keeps from its player, in studs a second.
const MOST_DROP_SPEED = 24
-- And what every dropped thing gets on top of that, downwards.
const FALL_SPEED = 1

export type Item = typeof(setmetatable(
	{} :: {
		-- What a farm's save holds. It changes first, then the model follows.
		Record: Types.PartRecord,
		Model: Model,
		Root: BasePart,
		-- A copy of the model as it came, for when Roblox destroys this one.
		Spare: Model,
		Hold: CFrame, -- where it sits in the hands, from the character's root
		-- Where it comes back to when it falls off the world, and where it lay
		-- still before that, in case it falls from there again.
		Rest: CFrame,
		Home: CFrame,
		Solids: { BasePart }, -- the pieces that collide while it lies around
		-- What holds it to the hands, the car or the van.
		Joint: Weld?,
	},
	Module
))

local function setSolid(item: Item, isSolid: boolean)
	for _, piece in item.Solids do
		piece.CanCollide = isSolid
	end
	for _, piece in item.Model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Massless = not isSolid
		end
	end
end

local function breakJoint(item: Item)
	if item.Joint then
		item.Joint:Destroy()
		item.Joint = nil
	end
end

local function setFree(item: Item, velocity: Vector3)
	-- The server keeps it, so no device can fling it.
	if not item:IsDestroyed() then
		item.Root:SetNetworkOwner(nil)
	end
	-- With no speed at all it would stay asleep and hang in the air, when its
	-- player stands still. FALL_SPEED wakes it.
	item.Root.AssemblyLinearVelocity = velocity - Vector3.yAxis * FALL_SPEED
	item.Root.AssemblyAngularVelocity = Vector3.zero
end

-- Nothing in a thing reports touches. What collides in its model does so while
-- it lies around.
local function takeSolids(model: Model): { BasePart }
	local solids: { BasePart } = {}
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.CanTouch = false
			if piece.CanCollide then
				table.insert(solids, piece)
			end
		end
	end
	return solids
end

local function holdOf(model: Model): CFrame
	local hold = model:GetAttribute("Hold")
	return if typeof(hold) == "CFrame" then hold else HOLD
end

-- Whether a thing can be put down here: nothing solid is there, or between
-- there and the body that puts it down.
local function hasRoom(item: Item, from: Vector3, place: CFrame): boolean
	local ignored: { Instance } = { item.Model }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end
	local around = OverlapParams.new()
	around.FilterType = Enum.RaycastFilterType.Exclude
	around.FilterDescendantsInstances = ignored
	around.RespectCanCollide = true
	local way = RaycastParams.new()
	way.FilterDescendantsInstances = ignored
	way.RespectCanCollide = true
	local size = item.Model:GetExtentsSize() * 0.9
	return #workspace:GetPartBoundsInBox(place, size, around) == 0
		and workspace:Raycast(from, place.Position - from, way) == nil
end

--[[
	Makes a model stand for a record, in this parent. Its Hold attribute may say
	how it sits in the hands, and Lies how it lies on the ground.
]]
function Module.new(record: Types.PartRecord, model: Model, parent: Instance): Item
	local root = model.PrimaryPart
	assert(root, "a thing needs a PrimaryPart")
	local spare = model:Clone()
	local solids = takeSolids(model)
	local new: Item = setmetatable({
		Record = record,
		Model = model,
		Root = root,
		Spare = spare,
		Hold = holdOf(model),
		Rest = model:GetPivot(),
		Home = model:GetPivot(),
		Solids = solids,
	}, Module)

	model:SetAttribute("Uid", record.u)
	model:SetAttribute("PartType", record.t)
	new:Show()
	-- A device gets the whole thing at once, with its bolt points.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(model, ItemSharedService.Tag)
	model.Parent = parent
	return new
end

-- A picture hides the colour of its piece. Only the mesh of a plain part can give a
-- picture a colour, so a rusty twin takes the place of a broken piece.
local function addTwin(piece: MeshPart)
	local twin = Instance.new("Part")
	twin.Name = ItemSharedService.RustyTwin
	twin.Size = piece.Size
	twin.CFrame = piece.CFrame
	twin.CanCollide = false
	twin.CanTouch = false
	twin.CanQuery = false
	twin.Massless = true
	twin.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0.3, 0.5)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = piece.MeshId
	mesh.TextureId = piece.TextureID
	mesh.Scale = piece.Size / piece.MeshSize:Max(0.001 * Vector3.one)
	mesh.VertexColor = Vector3.new(RUSTY.R, RUSTY.G, RUSTY.B)
	mesh.Parent = twin
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = piece
	weld.Part1 = twin
	weld.Parent = twin
	twin.Parent = piece
	piece.Transparency = 1
end

local function setPicture(piece: MeshPart, isWorn: boolean)
	local paint = piece:FindFirstChildWhichIsA("SurfaceAppearance")
	if paint then
		paint.Color = if isWorn then RUSTY else Color3.new(1, 1, 1)
		return
	end
	local twin = piece:FindFirstChild(ItemSharedService.RustyTwin)
	if isWorn and not twin and piece.TextureID ~= "" then
		addTwin(piece)
	elseif not isWorn and twin then
		twin:Destroy()
		piece.Transparency = 0
	end
end

-- Gives a broken thing the colour of rust and dirt, and a whole one its own, so
-- two of the same type can be told apart.
local function setWorn(model: Model, isWorn: boolean)
	for _, piece in model:GetDescendants() do
		if not piece:IsA("BasePart") or piece.Name == ItemSharedService.RustyTwin then
			continue
		end
		if piece:IsA("MeshPart") then
			setPicture(piece, isWorn)
		end
		local own = piece:GetAttribute("OwnColour")
		if isWorn and own == nil then
			piece:SetAttribute("OwnColour", piece.Color)
			piece.Color = piece.Color:Lerp(DIRT, DIRTY)
		elseif not isWorn and typeof(own) == "Color3" then
			piece:SetAttribute("OwnColour", nil)
			piece.Color = own
		end
	end
end

--[[
	Writes the record's place, bolts and state to the model, for the devices.
]]
function Module.Show(self: Item)
	local isBroken = ItemSharedService:StateOf(self.Record.c) == "broken"
	self.Model:SetAttribute("Broken", if isBroken then true else nil)
	setWorn(self.Model, isBroken)
	self.Model:SetAttribute("At", self.Record.at)
	self.Model:SetAttribute("Bolts", self.Record.b)
end

--[[
	Makes the thing look like this model from now on, which it takes over. Its own
	Model stays, because the devices know the thing by that one. Nothing holds it
	afterwards.
]]
function Module.Become(self: Item, look: Model)
	breakJoint(self)
	self.Spare:Destroy()
	self.Spare = look:Clone()
	self.Hold = holdOf(look)
	self.Solids = takeSolids(look)
	look:PivotTo(self.Model:GetPivot())
	local root = look.PrimaryPart :: BasePart
	local before = self.Model:GetChildren()
	-- The new pieces first, so the model is never empty
	for _, piece in look:GetChildren() do
		piece.Parent = self.Model
	end
	self.Model.PrimaryPart = root
	self.Root = root
	self.Model.Name = look.Name
	for _, name in { "Hold", "Lies", ItemSharedService.HandsAt, ItemSharedService.HandsOnBar } do
		self.Model:SetAttribute(name, look:GetAttribute(name))
	end
	for _, piece in before do
		piece:Destroy()
	end
	look:Destroy()
	self:Show()
end

-- It weighs nothing then. A Weld says where the thing goes, wherever the part is
-- by now, which a WeldConstraint doesn't.
local function join(item: Item, to: BasePart, offset: CFrame)
	breakJoint(item)
	setSolid(item, false)
	item.Model:PivotTo(to.CFrame * offset)
	local weld = Instance.new("Weld")
	weld.Name = "Held"
	weld.Part0 = to
	weld.Part1 = item.Root
	weld.C0 = to.CFrame:ToObjectSpace(item.Root.CFrame)
	weld.Parent = item.Root
	item.Joint = weld
end

--[[
	Holds the thing fast to a car or a van, at this offset from it.
]]
function Module.HoldFast(self: Item, to: BasePart, offset: CFrame)
	-- A thing out of somebody's hands is still their device's, and would make the
	-- whole vehicle theirs too. The server's springs then push a van that it no
	-- longer moves, and it tips over.
	const isKept = to:CanSetNetworkOwnership() and not to:GetNetworkOwnershipAuto()
	const owner = if isKept then to:GetNetworkOwner() else nil
	join(self, to, offset)
	if isKept then
		to:SetNetworkOwner(owner)
	end
end

function Module.PutInHands(self: Item, player: Player, body: BasePart)
	self.Record.at = Places.inHands(player.UserId)
	self.Record.b = nil
	join(self, body, self.Hold)
	self:Show()
end

--[[
	Lets go of the thing in front of a player's body, or where it is when they
	have none any more.
]]
function Module.PutDown(self: Item, body: BasePart?)
	breakJoint(self)
	self.Record.at = ItemSharedService.InWorld
	self.Record.b = nil
	local velocity = Vector3.zero
	if body then
		local place = body.CFrame * self.Hold
		if not hasRoom(self, body.Position, place) then
			place = body.CFrame * BEHIND
			if not hasRoom(self, body.Position, place) then
				-- At their feet, where they fit themselves
				place = body.CFrame
			end
		end
		self.Model:PivotTo(place)
		velocity = body.AssemblyLinearVelocity
		if velocity.Magnitude > MOST_DROP_SPEED then
			velocity = velocity.Unit * MOST_DROP_SPEED
		end
	end
	setSolid(self, true)
	setFree(self, velocity)
	self:Show()
end

local function letLie(item: Item)
	breakJoint(item)
	item.Record.at = ItemSharedService.InWorld
	item.Record.b = nil
	setSolid(item, true)
end

--[[
	Lays the thing down at this place, loose and at rest.
]]
function Module.LayAt(self: Item, position: Vector3)
	letLie(self)
	Lying.layDown(self.Model, position)
	self:SetHome()
	setFree(self, Vector3.zero)
	self:Show()
end

--[[
	The same for a thing that stands turned in just this way.
]]
function Module.StandAt(self: Item, place: CFrame)
	letLie(self)
	self.Rest, self.Home = place, place
	self:GoBack()
	self:Show()
end

--[[
	Says that the thing is safe where it is now, also if it moves.
]]
function Module.SetHome(self: Item)
	self.Rest = CFrame.new(self.Model:GetPivot().Position) * Lying.turnOf(self.Model)
	self.Home = self.Rest
end

--[[
	Puts a loose thing back where it was safe last.
]]
function Module.GoBack(self: Item)
	self.Model:PivotTo(self.Rest)
	self.Rest = self.Home
	setFree(self, Vector3.zero)
end

--[[
	Remembers where the thing is as a safe place, unless it moves too much for
	that. Somebody who falls with it, or a van that does, is not safe.
]]
function Module.NoteRest(self: Item)
	local velocity = self.Root.AssemblyLinearVelocity
	if self.Joint then
		if math.abs(velocity.Y) < FALLING then
			self.Rest = CFrame.new(self.Model:GetPivot().Position) * Lying.turnOf(self.Model)
		end
	elseif velocity.Magnitude < STILL then
		self.Rest = self.Model:GetPivot()
		self.Home = self.Rest
	end
end

function Module.HasFallen(self: Item): boolean
	return self.Root.Position.Y < self.Rest.Position.Y - LOST_DEPTH
end

--[[
	Whether the model is gone. Roblox destroys whatever falls far enough out of
	the world.
]]
function Module.IsDestroyed(self: Item): boolean
	return not self.Root:IsDescendantOf(workspace)
end

function Module.Destroy(self: Item)
	self.Model:Destroy()
	self.Spare:Destroy()
end

return Module
