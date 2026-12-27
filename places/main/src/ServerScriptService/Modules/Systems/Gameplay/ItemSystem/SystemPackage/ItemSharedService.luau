--!strict

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")

--[[
	How things reach the players' devices: as a tag and attributes on their
	models. The server writes them and every device reads them, so a player who
	joins late sees the same.

	A thing's model has the tag Tag and the attributes Uid, PartType, At and
	Bolts, which are the u, t, at and b of its record. All that lies around has
	the At "world", wherever it is. What somebody carries has "hands:<user id>".

	A vehicle with cargo places has the tag CargoTag and a Uid. Its PrimaryPart
	has an attachment for each place: cargo_1, cargo_2 and so on.

	Broken is true for a thing that is good for nothing any more. Note is a few words
	about it that stand in small on its button, such as how much is in a can. What is
	in a box has no model. The box's part has the tag BoxTag and says it in
	BoxAttributes.

	The hands find their places on a thing by its shape. One in two pieces, or with a
	thin rod, says it itself: HandsAt is how far from the middle of its box the right
	hand is, to the right, up and to the player, and the left hand is opposite.
	HandsOnBar is true if they go around something thin there.

	A player has the attribute CrewNumber, which gives their colour.
]]
local Module = {}

Module.Tag = "CarPart"
Module.CargoTag = "CargoVehicle"
Module.BoxTag = "ItemBox"
-- What a broken piece with a picture shows in its place
Module.RustyTwin = "RustyTwin"
Module.BoxAttributes = { Id = "BoxId", Title = "BoxTitle", Inside = "BoxInside" }
Module.InWorld = "world"
Module.Note = "Note"
Module.HandsAt = "HandsAt"
Module.HandsOnBar = "HandsOnBar"

export type State = "good" | "worn" | "broken"

-- One thing in a box
export type Inside = {
	Uid: string,
	Type: string,
	State: State,
}

-- One for each player of a crew. None of them is a ring's yellow or green.
const CREW_COLOURS = {
	Color3.fromRGB(96, 165, 255),
	Color3.fromRGB(255, 122, 190),
	Color3.fromRGB(64, 220, 205),
	Color3.fromRGB(255, 160, 70),
}

-- From this condition on a thing counts as good.
const GOOD = 50
const STATES: { [string]: State? } = { good = "good", worn = "worn", broken = "broken" }

-- How far a player reaches, as the server checks it: from the middle of the
-- character to the thing or the cargo place.
Module.Reach = 8
-- How far the device offers things. It is less than Reach, so walking on
-- while a message travels does not turn it down.
Module.OfferReach = 7
-- The same two for the cargo of a van. Its last places lie well inside the back
-- door, so people behind the van would have to walk right up to it.
Module.CargoReach = 9.5
Module.OfferCargoReach = 8.5

--[[
	The colour a player's name, rings and sleeves have.
]]
function Module:CrewColour(player: Player): Color3
	local number = player:GetAttribute("CrewNumber")
	local index = if typeof(number) == "number" then number else 1
	return CREW_COLOURS[(index - 1) % #CREW_COLOURS + 1]
end

--[[
	A thing's short name: "Wheel" for "Wheel (steel rim and tyre)".
]]
function Module:NameOf(partType: string): string
	local part = Parts.Types[partType]
	if part == nil then
		return partType
	end
	-- What comes after a bracket, a comma or "with" says what belongs to it.
	local short = string.match(part.Name, "^(.-)%s*[%(,]") or part.Name
	return string.match(short, "^(.-) with ") or short
end

--[[
	How much a thing weighs, in kg.
]]
function Module:MassOf(partType: string): number
	local part = Parts.Types[partType]
	return if part then part.Mass else 0
end

--[[
	One word for a condition from 0 to 100.
]]
function Module:StateOf(condition: number): State
	return if condition <= 0 then "broken" elseif condition < GOOD then "worn" else "good"
end

--[[
	What is in a box, as one text for an attribute, and back again.
]]
function Module:WriteInside(inside: { Inside }): string
	local words: { string } = {}
	for _, thing in inside do
		table.insert(words, `{thing.Uid}={thing.Type}={thing.State}`)
	end
	return table.concat(words, ",")
end

function Module:ReadInside(text: string): { Inside }
	local inside: { Inside } = {}
	for uid, partType, word in string.gmatch(text, "([^=,]+)=([^=,]+)=(%a+)") do
		local state: State? = if word then STATES[word] else nil
		if uid and partType and state then
			local thing: Inside = { Uid = uid, Type = partType, State = state }
			table.insert(inside, thing)
		end
	end
	return inside
end

--[[
	The cargo places of a vehicle, in order.
]]
function Module:CargoPoints(root: BasePart): { Attachment }
	local points: { Attachment } = {}
	for number = 1, Places.CargoPlaces do
		local point = root:FindFirstChild(`cargo_{number}`)
		if point == nil or not point:IsA("Attachment") then
			break
		end
		table.insert(points, point)
	end
	return points
end

return Module
