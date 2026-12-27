--!strict

const FarmLayout = require("../FarmLayout")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

type PartRecord = Types.PartRecord

const ROW, GAP = FarmLayout.ReturnRow, FarmLayout.ReturnGap
-- How far from the first place a thing that was in somebody's hands may be: a
-- save rounds.
const SAME_PLACE = 0.1

local function flatDistance(place: Vector3, numbers: { number }): number
	return Vector2.new(place.X - numbers[1], place.Z - numbers[3]).Magnitude
end

--[[
	Lays what a farm's save has away from the farm beside the barn door, each
	thing in a free place of its own. What was in somebody's hands is there
	already, all of it in the first place, so those get places too. What lies inside a
	piece of furniture comes out of the house as well. It changes the records, before
	anything of them is in the world.
]]
local function bringHome(records: { PartRecord }, yard: ItemServerService.Yard)
	local first = yard.Middle:PointToObjectSpace(yard.Return or yard.Middle.Position)
	local coming: { PartRecord } = {}
	local lying: { { number } } = {}
	for _, record in records do
		local numbers = record.p
		if record.at == "ground" then
			table.insert(coming, record)
		elseif record.at == "world" and numbers then
			local place = Vector3.new(numbers[1], numbers[2], numbers[3])
			if flatDistance(first, numbers) < SAME_PLACE or FarmLayout.isInFurniture(place) then
				table.insert(coming, record)
			else
				table.insert(lying, numbers)
			end
		end
	end

	local function isFree(place: Vector3): boolean
		for _, numbers in lying do
			if flatDistance(place, numbers) < GAP / 2 then
				return false
			end
		end
		return true
	end

	local number = 0
	for _, record in coming do
		local place: Vector3
		repeat
			place = first + GAP * Vector3.new(number % ROW, 0, number // ROW)
			number += 1
		until isFree(place)
		record.at = "world"
		record.p = { place.X, place.Y, place.Z }
	end
end

return bringHome
