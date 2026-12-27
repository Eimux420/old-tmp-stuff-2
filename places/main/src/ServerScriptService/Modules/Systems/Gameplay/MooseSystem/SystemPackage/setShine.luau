--!strict

const NAME = "LampShine"
-- A change smaller than this is not worth a new picture.
const STEP = 0.02

--[[
	Shows on this device how headlights light a thing: from 0, as it is, to 1. The
	colour lies over the thing as strongly as strength says then. It shines by
	itself, because Roblox's own light comes too late at speed on a phone
	(docs/specs/lamps-at-speed.md).
]]
local function setShine(thing: Instance, share: number, colour: Color3, strength: number)
	local shine = thing:FindFirstChild(NAME) :: Highlight?
	if share <= 0 then
		if shine then
			shine:Destroy()
		end
		return
	end
	local clear = 1 - strength * share
	if shine == nil then
		local new = Instance.new("Highlight")
		new.Name = NAME
		new.DepthMode = Enum.HighlightDepthMode.Occluded
		new.OutlineTransparency = 1
		new.FillColor = colour
		new.FillTransparency = clear
		new.Parent = thing
	elseif math.abs(shine.FillTransparency - clear) >= STEP * strength then
		shine.FillTransparency = clear
	end
end

return setShine
