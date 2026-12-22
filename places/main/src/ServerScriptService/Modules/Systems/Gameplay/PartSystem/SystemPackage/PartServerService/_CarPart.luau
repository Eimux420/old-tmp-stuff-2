--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

const FitRules = require("../FitRules")
const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")

--[[
	One part on the server: its save record, the model that stands for it, and
	what holds that model in place. It does as it is told. PartServerService
	decides who may do what.
]]
local Module = {}
Module.__index = Module

-- Where a part sits in the hands when its model does not say.
const HOLD = CFrame.new(0, -0.2, -2)
-- Where a part is put down when there is no room in front of the player:
-- behind them, where they came from.
const BEHIND = CFrame.new(0, 0, 3)
-- A part this far below its first place, or this far from it, is lost.
const LOST_DEPTH = 20
const LOST_DISTANCE = 90

export type CarPart = typeof(setmetatable(
	{} :: {
		-- What a farm's save holds. It changes first, then the model follows.
		Record: Types.PartRecord,
		Model: Model,
		Root: BasePart,
		-- A copy of the model as it came, for when Roblox destroys this one.
		Spare: Model,
		Mount: CFrame, -- the point that goes on the slot, from the root
		Hold: CFrame, -- where it sits in the hands, from the character's root
		Home: CFrame,
		Solids: { BasePart }, -- the pieces that collide while it lies around
		-- What holds it to the hands or to the car.
		Joint: Instance?,
		TurnedBy: { [number]: Player? }, -- by bolt
		FittedBy: Player?,
		FittedAt: number,
		-- Who has turned its bolts since it was fitted, or nil once that fit
		-- has counted.
		Helpers: { [Player]: boolean? }?,
	},
	Module
))

local function countBoltPoints(root: BasePart): number
	local count = 0
	while root:FindFirstChild(`Bolt{count + 1}`) do
		count += 1
	end
	return count
end

-- Writes the record's place and bolts to the model, for the clients.
local function show(carPart: CarPart)
	carPart.Model:SetAttribute("At", carPart.Record.at)
	carPart.Model:SetAttribute("Bolts", carPart.Record.b)
end

local function setSolid(carPart: CarPart, isSolid: boolean)
	for _, piece in carPart.Solids do
		piece.CanCollide = isSolid
	end
	for _, piece in carPart.Model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.Massless = not isSolid
		end
	end
end

local function breakJoint(carPart: CarPart)
	if carPart.Joint then
		carPart.Joint:Destroy()
		carPart.Joint = nil
	end
end

local function setFree(carPart: CarPart, velocity: Vector3)
	-- The server keeps it, so no client can fling it.
	if not carPart:IsDestroyed() then
		carPart.Root:SetNetworkOwner(nil)
	end
	-- With no speed at all it would stay asleep and hang in the air, when its
	-- player stands still. FallSpeed wakes it.
	local fall = Vector3.yAxis * PartConfig.FallSpeed
	carPart.Root.AssemblyLinearVelocity = velocity - fall
	carPart.Root.AssemblyAngularVelocity = Vector3.zero
end

-- Whether a part can be put down here without ending up in something solid.
local function hasRoom(carPart: CarPart, place: CFrame): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignored: { Instance } = { carPart.Model }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignored, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignored
	params.RespectCanCollide = true
	local size = carPart.Model:GetExtentsSize() * 0.9
	return #workspace:GetPartBoundsInBox(place, size, params) == 0
end

--[[
	Makes a model stand for a record, in this parent. Its PrimaryPart has an
	attachment "Mount" that goes on the slot, and "Bolt1", "Bolt2" and so on
	that look out of each bolt's head. Its Hold attribute may say how it sits
	in the hands.
]]
function Module.new(record: Types.PartRecord, model: Model, parent: Instance): CarPart
	local root = model.PrimaryPart
	assert(root, "a part needs a PrimaryPart with its points")
	local mount = root:FindFirstChild("Mount")
	assert(mount and mount:IsA("Attachment"), "a part needs a Mount")
	assert(
		countBoltPoints(root) == FitRules.boltCount(record.t),
		"a part needs a point for each bolt that Parts.luau gives it"
	)
	local spare = model:Clone()

	local solids = {}
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.CanTouch = false
			if piece.CanCollide then
				table.insert(solids, piece)
			end
		end
	end
	local hold = model:GetAttribute("Hold")
	local new: CarPart = setmetatable({
		Record = record,
		Model = model,
		Root = root,
		Spare = spare,
		Mount = mount.CFrame,
		Hold = if typeof(hold) == "CFrame" then hold else HOLD,
		Home = model:GetPivot(),
		Solids = solids,
		TurnedBy = {},
		FittedAt = 0,
	}, Module)

	model:SetAttribute("Uid", record.u)
	model:SetAttribute("PartType", record.t)
	show(new)
	-- A client gets the whole part at once, with its bolt points.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(model, PartSharedService.CarPartTag)
	model.Parent = parent
	return new
end

-- Weld, not WeldConstraint, for the hands: it says where the part goes,
-- wherever the character is by now.
function Module.PutInHands(self: CarPart, player: Player, body: BasePart)
	breakJoint(self)
	self.Record.at = PartSharedService:AtHands(player.UserId)
	self.Record.b = nil
	setSolid(self, false)
	self.Model:PivotTo(body.CFrame * self.Hold)
	local weld = Instance.new("Weld")
	weld.Name = "Hold"
	weld.Part0 = body
	weld.Part1 = self.Root
	weld.C0 = self.Hold
	weld.Parent = self.Root
	self.Joint = weld
	show(self)
end

--[[
	Lets go of the part in front of a player's body, or where it is when they
	have none any more.
]]
function Module.PutDown(self: CarPart, body: BasePart?)
	breakJoint(self)
	self.Record.at = PartSharedService.InWorld
	local velocity = Vector3.zero
	if body then
		local place = body.CFrame * self.Hold
		if not hasRoom(self, place) then
			place = body.CFrame * BEHIND
		end
		self.Model:PivotTo(place)
		velocity = body.AssemblyLinearVelocity
		if velocity.Magnitude > PartConfig.MaxDropSpeed then
			velocity = velocity.Unit * PartConfig.MaxDropSpeed
		end
	end
	setSolid(self, true)
	setFree(self, velocity)
	show(self)
end

--[[
	Puts the part on a car, with its bolts as they are in the record, or loose.
]]
function Module.PutInSlot(self: CarPart, carUid: string, carRoot: BasePart, slot: Attachment)
	breakJoint(self)
	self.Record.at = PartSharedService:AtSlot(carUid, slot.Name)
	self.Record.b = self.Record.b or Bolting.loose(FitRules.boltCount(self.Record.t))
	setSolid(self, false)
	self.Model:PivotTo(slot.WorldCFrame * self.Mount:Inverse())
	local weld = Instance.new("WeldConstraint")
	weld.Name = "Fitted"
	weld.Part0 = carRoot
	weld.Part1 = self.Root
	weld.Parent = self.Root
	self.Joint = weld
	show(self)
end

--[[
	Puts a loose part back where it started.
]]
function Module.GoHome(self: CarPart)
	self.Model:PivotTo(self.Home)
	setFree(self, Vector3.zero)
end

--[[
	The part's bolts, one digit each, or "" while it is on no car.
]]
function Module.Bolts(self: CarPart): string
	return self.Record.b or ""
end

function Module.SetStep(self: CarPart, bolt: number, step: number)
	self.Record.b = Bolting.withStep(self:Bolts(), bolt, step)
	show(self)
end

--[[
	Keeps a bolt for the player who turns it, or for nobody.
]]
function Module.SetTurner(self: CarPart, bolt: number, player: Player?)
	self.TurnedBy[bolt] = player
	local userId = if player then player.UserId else nil
	self.Model:SetAttribute(PartSharedService:TurnAttribute(bolt), userId)
end

function Module.HasFallen(self: CarPart): boolean
	return self.Root.Position.Y < self.Home.Position.Y - LOST_DEPTH
end

function Module.IsLost(self: CarPart): boolean
	local away = (self.Root.Position - self.Home.Position).Magnitude
	return self:HasFallen() or away > LOST_DISTANCE
end

--[[
	Whether the model is gone. Roblox destroys whatever falls far enough out of
	the world.
]]
function Module.IsDestroyed(self: CarPart): boolean
	return not self.Root:IsDescendantOf(workspace)
end

return Module
