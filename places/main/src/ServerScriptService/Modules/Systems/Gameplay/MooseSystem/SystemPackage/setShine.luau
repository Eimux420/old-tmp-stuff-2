--!strict

export type Look = {
	-- The colour that lies thinly over the thing
	Colour: Color3,
	-- How bright the lamp is, and how many studs it reaches
	Brightness: number,
	Range: number,
	-- Where the lamp stands: studs before the thing, and above the ground
	Before: number,
	Up: number,
}

const NAME = "LampShine"
-- Warm, as the lamps of an old car are
const LAMP_COLOUR = Color3.fromRGB(255, 236, 200)
const LAMP_ANGLE = 100
-- More of the colour than this hides the fur, and the picture on a sign.
const COVER = 0.2
-- Studs from the middle of a car to its nose, about. The lamp stands before it.
const NOSE = 8
const FLAT = Vector3.new(1, 0, 1)

local function hang(bearer: BasePart, thing: Model, look: Look): Attachment
	local lamp = Instance.new("Attachment")
	lamp.Name = NAME
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Angle = LAMP_ANGLE
	light.Color = LAMP_COLOUR
	light.Range = look.Range
	light.Parent = lamp
	local cover = Instance.new("Highlight")
	cover.Adornee = thing
	cover.DepthMode = Enum.HighlightDepthMode.Occluded
	cover.OutlineTransparency = 1
	cover.FillColor = look.Colour
	cover.Parent = lamp
	lamp.Parent = bearer
	return lamp
end

--[[
	Shows on this device how well the headlights of the car at from light a thing on
	the ground: from 0, as it is, to 1. The car's own light doesn't reach that far, and
	on a phone it comes too late at speed (docs/specs/lamps-at-speed.md). So a small
	lamp stands still before the thing, on the side of the car. The thin colour is
	there for a device that leaves out small lamps.
]]
local function setShine(thing: Model, share: number, from: Vector3, look: Look)
	local bearer = thing.PrimaryPart or thing:FindFirstChildWhichIsA("BasePart", true)
	-- The map there is not on this device yet.
	if bearer == nil then
		return
	end
	local old = bearer:FindFirstChild(NAME) :: Attachment?
	if share <= 0 then
		if old then
			old:Destroy()
		end
		return
	end

	local lamp = old or hang(bearer, thing, look)
	local place = thing:GetPivot().Position
	local way = (place - from) * FLAT
	local before = math.clamp((way.Magnitude - NOSE) / 2, 1, look.Before)
	local middle = place + Vector3.new(0, look.Up, 0)
	lamp.WorldCFrame = CFrame.lookAlong(middle - before * way.Unit, way.Unit)
	local light = lamp:FindFirstChildOfClass("SpotLight") :: SpotLight
	light.Brightness = look.Brightness * share
	local cover = lamp:FindFirstChildOfClass("Highlight") :: Highlight
	cover.FillTransparency = 1 - COVER * share
end

return setShine
