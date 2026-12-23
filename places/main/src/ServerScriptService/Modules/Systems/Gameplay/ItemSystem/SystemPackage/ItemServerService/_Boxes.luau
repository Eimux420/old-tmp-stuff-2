--!strict

const CollectionService = game:GetService("CollectionService")

const ItemSharedService = require("../ItemSharedService")

--[[
	The boxes that stand in the world. It knows where each one is, and tells the
	devices what is inside. The things themselves are ItemServerService's.
]]
local Module = {}

export type Box = {
	-- What stands in the place of its things: box:<Id>. Its first half is the
	-- farm, as in every ThingId.
	Id: string,
	At: BasePart,
	-- What is written on it, such as "MOTOR"
	Title: string,
}

const boxes: { [string]: Box? } = {}

--[[
	Takes a box into use, until its part is destroyed.
]]
function Module.add(box: Box)
	boxes[box.Id] = box
	box.At:SetAttribute(ItemSharedService.BoxAttributes.Id, box.Id)
	box.At:SetAttribute(ItemSharedService.BoxAttributes.Title, box.Title)
	box.At.Destroying:Connect(function()
		if boxes[box.Id] == box then
			boxes[box.Id] = nil
		end
	end)
end

--[[
	Tells the devices what is in a box now.
]]
function Module.show(id: string, inside: { ItemSharedService.Inside })
	local box = boxes[id]
	if box then
		box.At:SetAttribute(
			ItemSharedService.BoxAttributes.Inside,
			ItemSharedService:WriteInside(inside)
		)
		-- The tag comes last, so a device that hears of it can read the rest.
		CollectionService:AddTag(box.At, ItemSharedService.BoxTag)
	end
end

--[[
	The part of a box that is in the world, or nil.
]]
function Module.find(id: string): BasePart?
	local box = boxes[id]
	return if box and box.At:IsDescendantOf(workspace) then box.At else nil
end

return Module
