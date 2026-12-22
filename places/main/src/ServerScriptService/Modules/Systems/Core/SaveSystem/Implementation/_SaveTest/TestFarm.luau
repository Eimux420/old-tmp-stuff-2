--!strict

const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Types = require("@game/ServerScriptService/Modules/Shared/Types")

const SaveTypes = require("../../SystemPackage/SaveTypes")

type Farm = SaveTypes.Farm
type PartRecord = Types.PartRecord

const ID_LETTERS = "0123456789abcdefghijklmnopqrstuvwxyz"
-- The farm has used up this many ids before its Kettu, so its ids have three
-- letters, as on a farm that has been played for a while.
const FIRST_ID = 26_000
const TIGHT = 8
const PLACES = { "car", "stand", "box", "backpack", "yard", "lost" }
const BOXES = 12
-- Used, racing, and new, which a record leaves out.
const QUALITIES: { [number]: number } = { 0, 2 }
-- Studs around a building where a loose part can lie.
const YARD = 40

--[[
	A made-up farm that has all 55 parts of the Kettu, each in its own place
	and state. The save test and its specs save it, load it and compare it.
]]
local Module = {}

local function hundredths(random: Random, min: number, max: number): number
	return random:NextInteger(math.round(min * 100), math.round(max * 100)) / 100
end

-- Ids come from a counter, written with digits and letters.
local function idOf(number: number): string
	local id = ""
	local left = number
	repeat
		local digit = left % #ID_LETTERS
		id = string.sub(ID_LETTERS, digit + 1, digit + 1) .. id
		left = left // #ID_LETTERS
	until left == 0
	return id
end

local function boltsOf(typeId: string, random: Random): string?
	local bolts = ""
	for _, group in (Parts.Types[typeId] :: Parts.PartType).Bolts do
		for _ = 1, group.Count do
			bolts ..= tostring(random:NextInteger(0, TIGHT))
		end
	end
	return if bolts == "" then nil else bolts
end

local function valueOf(rule: PartValues.Value, random: Random): number
	if rule.Options then
		return rule.Options[random:NextInteger(1, #rule.Options)]
	elseif rule.IsWhole then
		return random:NextInteger(rule.Min, rule.Max)
	end
	return hundredths(random, rule.Min, rule.Max)
end

-- A record leaves out the values that are as in a new part.
local function extraOf(typeId: string, random: Random): { [string]: number }?
	local extra: { [string]: number } = {}
	for key, rule in PartValues.ByType[typeId] :: { [string]: PartValues.Value } do
		local value = valueOf(rule, random)
		if value ~= rule.Default then
			extra[key] = value
		end
	end
	return if next(extra) then extra else nil
end

-- Fitted parts have bolts, and parts in the yard a position.
local function place(part: PartRecord, slot: Parts.Slot, kind: string, random: Random)
	if kind == "car" or kind == "stand" then
		local isOnStand = kind == "stand" and slot.IsOnEngine
		part.at = if isOnStand then `stand:s1:{slot.Id}` else `car:v1:{slot.Id}`
		part.b = boltsOf(part.t, random)
	elseif kind == "box" then
		part.at = `box:c{random:NextInteger(1, BOXES)}`
	elseif kind == "backpack" then
		part.at = `bp:{random:NextInteger(1, 10_000_000)}`
	elseif kind == "yard" then
		part.at = "world"
		part.p = {
			hundredths(random, -YARD, YARD),
			hundredths(random, 0, 6),
			hundredths(random, -YARD, YARD),
		}
	else
		part.at = "lost"
	end
end

local function randomPart(id: string, slot: Parts.Slot, kind: string, random: Random): PartRecord
	local typeId = slot.Factory :: string
	local part: PartRecord = {
		u = id,
		t = typeId,
		at = "",
		c = hundredths(random, 0, 100),
		q = QUALITIES[random:NextInteger(1, 3)],
		x = extraOf(typeId, random),
	}
	place(part, slot, kind, random)
	return part
end

-- Which kind of place each part gets. They take turns, so every kind is there.
local function newKinds(random: Random): (number: number) -> string
	local first = random:NextInteger(1, #PLACES)
	return function(number: number): string
		return PLACES[(first + number) % #PLACES + 1]
	end
end

-- The Kettu's own slots, by their number from 1 to 55.
local function kettuSlots(): { Parts.Slot }
	local slots = {}
	for _, slot in Parts.SlotList do
		if slot.Number then
			slots[slot.Number] = slot
		end
	end
	return slots
end

Module.Slots = kettuSlots()

--[[
	Makes the farm. Part n in the list is the one of slot number n. The same
	random numbers make the same farm again.
]]
function Module.build(random: Random): Farm
	local parts = {}
	local kindOf = newKinds(random)
	for number, slot in Module.Slots do
		parts[number] = randomPart(idOf(FIRST_ID + number), slot, kindOf(number), random)
	end
	return {
		parts = parts,
		vehicles = {
			{
				v = "v1",
				k = "kettu",
				x = {
					te = -12.5,
					tet = 1797957600,
					odo = 48211.37,
					stk = 11.25,
					frost = 60,
					sunk = 0,
				},
			},
		},
	}
end

-- Gives every part another condition, and new random values for all the rest.
-- Only its id and its type stay.
function Module.mixUp(farm: Farm, random: Random)
	local kindOf = newKinds(random)
	for number, slot in Module.Slots do
		local old = farm.parts[number]
		local new: PartRecord
		repeat
			new = randomPart(old.u, slot, kindOf(number), random)
		until new.c ~= old.c
		farm.parts[number] = new
	end
end

return Module
