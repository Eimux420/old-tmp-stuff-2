--!strict

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

--[[
	Where a part fits, from the parts data alone. Both sides use it: the client
	to colour the ghost, the server to decide.
]]

-- What a place on the car says to the part someone holds.
export type Answer =
	"Fits" -- the green ghost
	| "Blocked" -- the orange one: another part goes first
	| "Taken" -- a red X
	| "Wrong" -- a red X

-- Whether a slot of this car has its part.
export type IsFilled = (slotId: string) -> boolean

local Module = {}

--[[
	What a slot says to a part. The second value is the slot that has to be
	filled first, when it is Blocked.
]]
function Module.check(partType: string, slotId: string, isFilled: IsFilled): (Answer, string?)
	local part = Parts.Types[partType]
	local slot = Parts.Slots[slotId]
	if part == nil or slot == nil or not table.find(part.Slots, slotId) then
		return "Wrong", nil
	end
	if isFilled(slotId) then
		return "Taken", nil
	end
	for _, first in slot.FitFirst do
		if not isFilled(first) then
			return "Blocked", first
		end
	end
	return "Fits", nil
end

--[[
	The filled slots whose parts sit on this one. They come off first.
]]
function Module.sitsOn(slotId: string, isFilled: IsFilled): { string }
	local list = {}
	for _, slot in Parts.SlotList do
		if table.find(slot.FitFirst, slotId) and isFilled(slot.Id) then
			table.insert(list, slot.Id)
		end
	end
	return list
end

function Module.boltCount(partType: string): number
	local part = Parts.Types[partType]
	local count = 0
	if part then
		for _, bolts in part.Bolts do
			count += bolts.Count
		end
	end
	return count
end

--[[
	The size of each bolt in mm, in the order of the part's bolt points.
]]
function Module.boltSizes(partType: string): { number }
	local part = Parts.Types[partType]
	local sizes = {}
	if part then
		for _, bolts in part.Bolts do
			for _ = 1, bolts.Count do
				table.insert(sizes, bolts.Size)
			end
		end
	end
	return sizes
end

return Module
