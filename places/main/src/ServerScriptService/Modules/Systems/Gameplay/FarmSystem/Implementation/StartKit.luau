--!strict

const FarmLayout = require("./FarmLayout")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")

type NewThing = ItemServerService.NewThing

const GOOD = 75
const BROKEN = 0
const TIGHT = "8"

--[[
	What a new farm has of the Kettu, made from the barn column of file 01.
	Phase 1 does a few things in its own way, and those stand here, so
	Shared/Data/Parts stays the plan's.
]]
local Module = {}

type Change = { Place: "Floor"?, Box: string?, Condition: number? }

const CHANGES: { [string]: Change? } = {
	-- Phase 1 sells no pistons, so these have to do.
	pistons = { Condition = GOOD },
	-- One of the first things to replace, so it lies where you see it.
	battery = { Place = "Floor" },
	-- Without them the box BODY would be empty.
	radiator = { Box = "body" },
	exhaust = { Box = "body" },
}

const BOX_OF: { [Parts.Group]: string? } = { Body = "body", Interior = "seats" }

local function boltsOf(typeId: string): string?
	local count = 0
	for _, bolts in (Parts.Types[typeId] :: Parts.PartType).Bolts do
		count += bolts.Count
	end
	return if count > 0 then string.rep(TIGHT, count) else nil
end

--[[
	The things of a new farm, in the order of file 01. barn is where the barn
	stands in the world, for those that lie in it.
]]
function Module.getThings(farmId: string, kettuId: string, barn: CFrame): { NewThing }
	local function idOf(holder: string): string
		return FarmLayout.getHolderId(farmId, holder)
	end
	local things: { NewThing } = {}
	local wheels = 0
	for _, slot in Parts.SlotList do
		local start = slot.Barn
		if start == nil or start.State == "Missing" or slot.Factory == nil then
			continue
		end
		local change: Change = CHANGES[slot.Id] or {}
		local thing: NewThing = {
			Type = slot.Factory,
			At = Places.inBox(idOf(change.Box or BOX_OF[slot.Group] or "motor")),
			Condition = change.Condition or if start.State == "Good" then GOOD else BROKEN,
			Quality = 0,
		}
		if change.Place == "Floor" then
			thing.At = barn * FarmLayout.Battery
		elseif start.Place == "Wall" then
			wheels += 1
			thing.At = barn * FarmLayout.Wheels[wheels]
		elseif start.Place == "Fitted" then
			thing.At = Places.onCar(kettuId, slot.Id)
			thing.Bolts = boltsOf(slot.Factory)
		elseif start.Place == "Stand" then
			thing.At = Places.onStand(idOf(FarmLayout.StandId), slot.Id)
		end
		table.insert(things, thing)
	end
	return things
end

return Module
