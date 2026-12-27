--!strict

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

const FitRules = require("../FitRules")
const PartConfig = require("../PartConfig")
const PartWorld = require("./_PartWorld")

--[[
	Where work waits near the player: a part whose bolts are not tight, an empty
	place that takes its part right now, and a broken part where the whole one in
	their hands goes.
]]
local Module = {}

-- Places nearer to each other than this, in studs, share one mark, such as
-- those of the engine on its stand.
const APART = 1.5

export type Place = {
	Key: string, -- stays the same while it is the same place
	Point: Attachment,
	IsLoose: boolean, -- it has a part that is not tight, or that has to come out
}

local function partIn(
	carParts: { PartWorld.CarPart },
	carUid: string,
	slotId: string
): PartWorld.CarPart?
	for _, carPart in carParts do
		if carPart.CarUid == carUid and carPart.SlotId == slotId then
			return carPart
		end
	end
	return nil
end

local function isNearOne(places: { Place }, point: Attachment): boolean
	for _, place in places do
		if (place.Point.WorldPosition - point.WorldPosition).Magnitude < APART then
			return true
		end
	end
	return false
end

-- With a part in the hands only its own places count.
local function takesPart(slotId: string, car: PartWorld.Car, carried: PartWorld.CarPart?): boolean
	local slot = Parts.Slots[slotId]
	local partType = if carried then carried.Type elseif slot then slot.Factory else nil
	return partType ~= nil and FitRules.check(partType, slotId, car.IsFilled) == "Fits"
end

local function hasOldOne(slotId: string, car: PartWorld.Car, carried: PartWorld.CarPart?): boolean
	return carried ~= nil
		and not carried.IsBroken
		and car.HasBroken(slotId)
		and FitRules.check(carried.Type, slotId, car.IsFilled) == "Taken"
end

--[[
	The places that get a mark. Loose parts come first, as they are what the
	player has begun. carried is the part in their hands.
]]
function Module.find(
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car },
	from: Vector3,
	carried: PartWorld.CarPart?
): { Place }
	local loose: { Place }, empty: { Place } = {}, {}
	for _, car in cars do
		for _, point in car.Slots do
			if (point.WorldPosition - from).Magnitude > PartConfig.MarkReach then
				continue
			end
			local key = `{car.Uid}:{point.Name}`
			local carPart = partIn(carParts, car.Uid, point.Name)
			local isLoose = carPart ~= nil and carried == nil and Bolting.score(carPart.Bolts) < 1
			if isLoose or hasOldOne(point.Name, car, carried) then
				table.insert(loose, { Key = key, Point = point, IsLoose = true })
			elseif carPart == nil and takesPart(point.Name, car, carried) then
				table.insert(empty, { Key = key, Point = point, IsLoose = false })
			end
		end
	end
	local places: { Place } = {}
	for _, list in { loose, empty } do
		-- In a fixed order, so that a mark stays where it is while they walk.
		table.sort(list, function(a, b)
			return a.Key < b.Key
		end)
		for _, place in list do
			if not isNearOne(places, place.Point) then
				table.insert(places, place)
			end
		end
	end
	return places
end

return Module
