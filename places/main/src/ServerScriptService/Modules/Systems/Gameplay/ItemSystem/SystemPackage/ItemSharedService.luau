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
]]
local Module = {}

Module.Tag = "CarPart"
Module.CargoTag = "CargoVehicle"
Module.InWorld = "world"

-- How far a player reaches, as the server checks it: from the middle of the
-- character to the thing or the cargo place.
Module.Reach = 8
-- How far the device offers things. It is less than Reach, so walking on
-- while a message travels does not turn it down.
Module.OfferReach = 7

--[[
	A thing's short name: "Wheel" for "Wheel (steel rim and tyre)".
]]
function Module:NameOf(partType: string): string
	local part = Parts.Types[partType]
	if part == nil then
		return partType
	end
	local short = string.match(part.Name, "^(.-)%s*%(")
	return short or part.Name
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
