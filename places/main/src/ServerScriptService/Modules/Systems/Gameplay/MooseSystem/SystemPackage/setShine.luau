--!strict

export type Look = {
	-- The colour that lies over the thing, and how much of it, from 0 to 1, while the
	-- car is far away
	Colour: Color3,
	FarCover: number,
	-- How bright the lamp is, and how many studs it reaches
	Brightness: number,
	Range: number,
	-- Where the lamp stands, as the driver sees it: studs to the right of the thing,
	-- above the ground and before the thing. On the driver's own line every flat side
	-- would shine back at them like a mirror.
	Lamp: Vector3,
	-- How far above the ground it looks
	Aim: number,
}

const NAME = "LampShine"
-- Warm, as the lamps of an old car are
const LAMP_COLOUR = Color3.fromRGB(255, 236, 200)
const LAMP_ANGLE = 100
-- How much of the colour lies over the thing while the car is near. More of it would
-- hide the fur, and the picture on a sign.
const NEAR_COVER = 0.25
-- Studs to a car that is near, and to one that is far away
const NEAR = 30
const FAR = 120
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
	on a phone it comes too late at speed (docs/specs/lamps-at-speed.md). So the thing
	has a small lamp of its own, on the car's side. In the lowest picture quality the
	light of a lamp that walks with a moose comes too late as well, and there the
	colour alone shows it.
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
	local seen = CFrame.lookAlong(place, way)
	lamp.WorldCFrame = CFrame.lookAt(seen * look.Lamp, place + Vector3.new(0, look.Aim, 0))
	local light = lamp:FindFirstChildOfClass("SpotLight") :: SpotLight
	light.Brightness = look.Brightness * share
	local cover = lamp:FindFirstChildOfClass("Highlight") :: Highlight
	local far = math.clamp((way.Magnitude - NEAR) / (FAR - NEAR), 0, 1)
	cover.FillTransparency = 1 - share * math.lerp(NEAR_COVER, look.FarCover, far)
end

return setShine
