--!strict

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)

const FitRules = require("../FitRules")
const PartSharedService = require("../PartSharedService")

--[[
	A thing that is fitted on a car: its bolts, and whose hands are on them. It
	does as it is told. PartServerService decides who may do what.
]]
local Module = {}
Module.__index = Module

export type CarPart = typeof(setmetatable(
	{} :: {
		Item: ItemServerService.Item,
		TurnedBy: { [number]: Player? }, -- by bolt
		FittedBy: Player?,
		FittedAt: number,
		-- Who has turned its bolts since it was fitted, or nil once that fit
		-- has counted.
		Helpers: { [Player]: boolean? }?,
	},
	Module
))

local function mountOf(root: BasePart): Attachment?
	local mount = root:FindFirstChild("Mount")
	return if mount and mount:IsA("Attachment") then mount else nil
end

local function countBoltPoints(root: BasePart): number
	local count = 0
	while root:FindFirstChild(`Bolt{count + 1}`) do
		count += 1
	end
	return count
end

--[[
	Stops with an error when a model can't be a part of this type. Its
	PrimaryPart needs an attachment "Mount" that goes on the slot, and "Bolt1",
	"Bolt2" and so on that look out of each bolt's head.
]]
function Module.check(partType: string, model: Model)
	local root = model.PrimaryPart
	assert(root, "a part needs a PrimaryPart with its points")
	assert(mountOf(root), "a part needs a Mount")
	assert(
		countBoltPoints(root) == FitRules.boltCount(partType),
		"a part needs a point for each bolt that Parts.luau gives it"
	)
end

--[[
	Puts a thing in the slot of a car, with its bolts as they are in the record,
	or loose.
]]
function Module.new(item: ItemServerService.Item, carUid: string, slot: Attachment): CarPart
	local record = item.Record
	Module.check(record.t, item.Model)
	record.at = PartSharedService:AtSlot(carUid, slot.Name)
	record.b = record.b or Bolting.loose(FitRules.boltCount(record.t))
	local mount = mountOf(item.Root) :: Attachment
	-- From the pivot, which can be elsewhere than the middle of the root
	local fromPivot = item.Model:GetPivot():ToObjectSpace(mount.WorldCFrame)
	item:HoldFast(slot.Parent :: BasePart, slot.CFrame * fromPivot:Inverse())
	item:Show()
	local carPart: CarPart = setmetatable({ Item = item, TurnedBy = {}, FittedAt = 0 }, Module)
	-- One that comes back half tight counts for whoever finishes it.
	carPart.Helpers = if carPart:IsTight() then nil else {}
	return carPart
end

--[[
	The part's bolts, one digit each.
]]
function Module.Bolts(self: CarPart): string
	return self.Item.Record.b or ""
end

function Module.IsTight(self: CarPart): boolean
	return Bolting.score(self:Bolts()) >= 1
end

function Module.SetStep(self: CarPart, bolt: number, step: number)
	self.Item.Record.b = Bolting.withStep(self:Bolts(), bolt, step)
	self.Item:Show()
end

--[[
	Keeps a bolt for the player who turns it, or for nobody.
]]
function Module.SetTurner(self: CarPart, bolt: number, player: Player?)
	self.TurnedBy[bolt] = player
	local userId = if player then player.UserId else nil
	self.Item.Model:SetAttribute(PartSharedService:TurnAttribute(bolt), userId)
end

return Module
