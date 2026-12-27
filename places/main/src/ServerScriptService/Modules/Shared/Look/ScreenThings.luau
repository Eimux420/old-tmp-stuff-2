--!strict

--[[
	Where the things are that something else on the screen has to know of, such as the
	thermometer. A mark that moves over the screen keeps off them. Whoever draws such a
	thing adds it once, and it may hide and come back as it likes:

		ScreenThings.add("Needs", frame)
]]
local Module = {}

export type Name =
	"Needs" -- the thermometer and the slice of bread at the left edge
	| "Card" -- something to read beside them
	| "UseButton" -- the one button, over its thing
	| "Goal" -- the page with what to do next, at the top
	| "PlaceMark" -- the yellow mark over the place where a new player goes next
	| "Bag" -- the button that opens the bag, in the top right corner
	| "Food" -- in the open bag, the first one that is against hunger
	| "View" -- the one beside it, for the view from outside
	| "Drop" -- the strip that puts down what they carry, at the bottom
	| "Run" -- on a touch screen, what is under the two thumbs
	| "Jump"
	| "Stick"
	| "SeatButtons" -- in a seat, the row at the top right
	| "Handbrake"
	| "Choke" -- while the engine is being started, its lever at the left
	| "StartHelp" -- the lights and the words beside that
	| "Start"

-- By name
const things: { [string]: GuiObject? } = {}

-- Whether a player sees it, as far as Roblox's Visible and Enabled say
local function isShown(thing: GuiObject): boolean
	local at: Instance? = thing
	while at do
		if at:IsA("LayerCollector") then
			return at.Enabled
		elseif at:IsA("GuiObject") and not at.Visible then
			return false
		end
		at = at.Parent
	end
	return false
end

--[[
	Says that this is the thing of that name now. One that is destroyed counts as hidden.
]]
function Module.add(name: Name, thing: GuiObject)
	things[name] = thing
end

--[[
	The places of those that show now, in the space of this ScreenGui.
]]
function Module.find(names: { Name }, inside: GuiBase2d): { Rect }
	local found: { Rect } = {}
	for _, name in names do
		local thing = things[name]
		if thing and isShown(thing) then
			local corner = thing.AbsolutePosition - inside.AbsolutePosition
			table.insert(found, Rect.new(corner, corner + thing.AbsoluteSize))
		end
	end
	return found
end

return Module
