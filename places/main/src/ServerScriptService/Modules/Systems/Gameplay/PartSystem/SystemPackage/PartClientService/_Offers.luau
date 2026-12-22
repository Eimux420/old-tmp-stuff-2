--!strict

const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")

const FitRules = require("../FitRules")
const Palette = require("./_Palette")
const PartConfig = require("../PartConfig")
const PartSharedService = require("../PartSharedService")
const PartWorld = require("./_PartWorld")
const WalkView = require("./_WalkView")

--[[
	What a player on foot can do right here: with the parts in reach, or with
	the one in their hands. It only finds that out, and does none of it.
]]
local Module = {}

-- How much looking a quarter turn away from a thing counts against it, in
-- studs. At 10, the nearer of two parts side by side won while the player
-- looked straight at the other one.
const LOOK_WEIGHT = 30
-- How near a slot must be to say that a part does not go there.
const WRONG_REACH = 5
-- How much an answer counts against its slot, in studs. So a slot where the
-- part goes wins, unless the player looks at another one. A wheel's slot is in
-- the same place as the front corner's, and "taken" tells a player with a
-- wheel more there than "wrong".
const ANSWER_WEIGHTS: { [FitRules.Answer]: number } = {
	Fits = 0,
	Blocked = 0,
	Taken = 3,
	Wrong = 4,
}

export type Kind =
	"PickUp"
	| "Work" -- opens Work mode
	| "LiftOff" -- for a fitted part without bolts
	| FitRules.Answer -- what a slot says to the part in the hands

export type Offer = {
	Key: string, -- stays the same while it is about the same thing
	Kind: Kind,
	CarPart: PartWorld.CarPart,
	SlotId: string, -- "" for a loose part
	Place: Attachment | BasePart,
	Text: string,
	Look: Palette.Look,
}

const LOOKS: { [FitRules.Answer]: Palette.Look } = {
	Fits = "Fits",
	Blocked = "Blocked",
	Taken = "Refused",
	Wrong = "Refused",
}

local function positionOf(place: Attachment | BasePart): Vector3
	return if place:IsA("Attachment") then place.WorldPosition else place.Position
end

-- How far something is, as if things the player does not look at were
-- farther away.
local function weigh(at: Vector3, from: Vector3): number
	local view = workspace.CurrentCamera.CFrame
	local way, look = at - view.Position, view.LookVector
	if WalkView:IsBehind() then
		-- From behind, the player looks along the ground.
		way = (at - from) * Vector3.new(1, 0, 1)
		look *= Vector3.new(1, 0, 1)
	end
	local distance = (at - from).Magnitude
	if way.Magnitude < 0.1 or look.Magnitude < 0.1 then
		return distance
	end
	return distance + (1 - way.Unit:Dot(look.Unit)) * LOOK_WEIGHT
end

local function newOffer(carPart: PartWorld.CarPart, kind: Kind, text: string): Offer
	return {
		Key = `{carPart.Uid}:{kind}`,
		Kind = kind,
		CarPart = carPart,
		SlotId = carPart.SlotId or "",
		Place = carPart.Root,
		Text = text,
		Look = "Action",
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
		local name = string.lower(PartSharedService:PartName(carPart.Type))
		local slotId, car = carPart.SlotId, carOf(carPart, cars)
		if carPart.At == PartSharedService.InWorld then
			table.insert(offers, newOffer(carPart, "PickUp", `Pick up {name}`))
		elseif slotId and car and #FitRules.sitsOn(slotId, car.IsFilled) == 0 then
			local slotName = string.lower(PartSharedService:SlotName(slotId))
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
	partType: string,
	slotId: string,
	answer: FitRules.Answer,
	first: string?
): string
	local name = PartSharedService:PartName(partType)
	if answer == "Fits" then
		return `Fit {string.lower(name)}`
	elseif answer == "Blocked" then
		return `{PartSharedService:SlotName(first or slotId)} goes on first`
	elseif answer == "Taken" then
		return "This spot is taken"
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
		Text = slotText(carPart.Type, slotId, answer, first),
		Look = LOOKS[answer],
	}
end

--[[
	What the best slot near the player says to the part in their hands.
]]
function Module.carrying(carPart: PartWorld.CarPart, cars: { PartWorld.Car }, from: Vector3): Offer?
	local best: Offer? = nil
	local lightest = math.huge
	for _, car in cars do
		for _, point in car.Root:GetChildren() do
			if not point:IsA("Attachment") then
				continue
			end
			local distance = (point.WorldPosition - from).Magnitude
			if distance > PartConfig.GhostReach then
				continue
			end
			local answer: FitRules.Answer, first: string? =
				FitRules.check(carPart.Type, point.Name, car.IsFilled)
			if answer == "Wrong" and distance > WRONG_REACH then
				continue
			end
			local weight = weigh(point.WorldPosition, from) + ANSWER_WEIGHTS[answer]
			if weight < lightest then
				best = newSlotOffer(carPart, car, point, answer, first)
				lightest = weight
			end
		end
	end
	return best
end

--[[
	The offer the player means: the nearest one they look at.
]]
function Module.best(offers: { Offer }, from: Vector3): Offer?
	local best: Offer? = nil
	local lightest = math.huge
	for _, offer in offers do
		local weight = weigh(positionOf(offer.Place), from)
		if weight < lightest then
			best = offer
			lightest = weight
		end
	end
	return best
end

return Module
