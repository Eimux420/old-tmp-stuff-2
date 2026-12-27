--!strict

const UseLooks =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseLooks")
const UseRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseRules")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")

const FitRules = require("../FitRules")
const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./_PartWorld")

--[[
	What a player on foot can do right here: with the parts in reach, or with
	the one in their hands. It only finds that out, and does none of it.
]]
local Module = {}

-- How near a slot must be to say that a part does not go there.
const WRONG_REACH = 5
-- How much an answer counts against its slot, in studs. So a slot where the
-- part goes wins, unless the player looks at another one. A wheel's slot is in
-- the same place as the front corner's, and "taken" tells a player with a
-- wheel more there than "wrong".
const ANSWER_WEIGHTS: { [FitRules.Answer]: number } = {
	Fits = 0,
	Blocked = 0,
	Taken = 9,
	Wrong = 10,
}

-- Whoever brings a part to its spot wants to fit it there, and not to shut the
-- car door beside it.
const FIT_WEIGHT = -3

export type Kind =
	"Work" -- opens Work mode
	| "LiftOff" -- for a fitted part without bolts
	| FitRules.Answer -- what a slot says to the part in the hands

export type Offer = {
	Key: string, -- stays the same while it is about the same thing
	Kind: Kind,
	CarPart: PartWorld.CarPart,
	SlotId: string,
	Place: Attachment | BasePart,
	Text: string,
	Look: UseLooks.Look,
	Weight: number, -- studs that count against it
}

const LOOKS: { [FitRules.Answer]: UseLooks.Look } = {
	Fits = "Fits",
	Blocked = "Blocked",
	Taken = "Refused",
	Wrong = "Refused",
}

local function newOffer(carPart: PartWorld.CarPart, kind: Kind, text: string): Offer
	return {
		Key = `{carPart.Uid}:{kind}`,
		Kind = kind,
		CarPart = carPart,
		SlotId = carPart.SlotId or "",
		Place = carPart.Root,
		Text = text,
		Look = "Action",
		Weight = 0,
	}
end

local function carOf(carPart: PartWorld.CarPart, cars: { PartWorld.Car }): PartWorld.Car?
	for _, car in cars do
		if car.Uid == carPart.CarUid then
			return car
		end
	end
	return nil
end

--[[
	What a player with empty hands can do with the parts in reach.
]]
function Module.onFoot(
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car },
	from: Vector3
): { Offer }
	local offers = {}
	for _, carPart in carParts do
		if (carPart.Root.Position - from).Magnitude > PartConfig.OfferReach then
			continue
		end
		local name = string.lower(PartSharedService:PartName(carPart.Type, carPart.IsBroken))
		local slotId, car = carPart.SlotId, carOf(carPart, cars)
		local isFree = slotId ~= nil
			and car ~= nil
			and #FitRules.sitsOn(slotId, car.IsFilled) == 0
			and not car.IsHeld(slotId)
			and not car.IsCovered(slotId)
		if slotId and isFree then
			local slotName = string.lower(PartSharedService:SlotName(slotId, carPart.IsBroken))
			table.insert(
				offers,
				if carPart.Bolts == ""
					then newOffer(carPart, "LiftOff", `Lift off {name}`)
					else newOffer(carPart, "Work", `Work on {slotName}`)
			)
		end
	end
	return offers
end

local function slotText(
	carPart: PartWorld.CarPart,
	car: PartWorld.Car,
	slotId: string,
	answer: FitRules.Answer,
	first: string?
): string
	local name = PartSharedService:PartName(carPart.Type, carPart.IsBroken)
	if answer == "Fits" then
		return `Fit {string.lower(name)}`
	elseif answer == "Blocked" then
		return `First fit {string.lower(PartSharedService:SlotName(first or slotId))}`
	elseif answer == "Taken" then
		return if car.HasBroken(slotId) and not carPart.IsBroken
			then "Take the old one out first"
			else "This spot is taken"
	elseif answer == "Wrong" then
		return `{name} does not go here`
	end
	return exhaustiveMatch(answer)
end

local function newSlotOffer(
	carPart: PartWorld.CarPart,
	car: PartWorld.Car,
	point: Attachment,
	answer: FitRules.Answer,
	first: string?
): Offer
	local slotId = point.Name
	return {
		Key = `{car.Uid}:{slotId}:{answer}`,
		Kind = answer,
		CarPart = carPart,
		SlotId = slotId,
		Place = point,
		Text = slotText(carPart, car, slotId, answer, first),
		Look = LOOKS[answer],
		Weight = if answer == "Fits" then FIT_WEIGHT else ANSWER_WEIGHTS[answer],
	}
end

--[[
	What the best slot near the player says to the part in their hands. A slot
	behind a shut door says nothing, so the button opens the door first.
]]
function Module.carrying(carPart: PartWorld.CarPart, cars: { PartWorld.Car }, from: Vector3): Offer?
	local view = workspace.CurrentCamera.CFrame
	local best: Offer? = nil
	local lightest = math.huge
	for _, car in cars do
		for _, point in car.Slots do
			local distance = (point.WorldPosition - from).Magnitude
			if distance > PartConfig.GhostReach or car.IsCovered(point.Name) then
				continue
			end
			local answer: FitRules.Answer, first: string? =
				FitRules.check(carPart.Type, point.Name, car.IsFilled)
			if answer == "Wrong" and distance > WRONG_REACH then
				continue
			end
			local weight = UseRules.weigh(point.WorldPosition, from, view) + ANSWER_WEIGHTS[answer]
			if weight < lightest then
				best = newSlotOffer(carPart, car, point, answer, first)
				lightest = weight
			end
		end
	end
	return best
end

return Module
