--!strict

const INK = Color3.fromRGB(38, 44, 72)
const PIXELS_PER_STUD = 60

--[[
	Writes words in Halvor's hand on the front of a part. They look like the ones on his
	notes, which the story hangs up (StorySystem, NotePapers).
]]
local function writeByHand(part: BasePart, words: string, ink: Color3?)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS_PER_STUD
	surface.LightInfluence = 0.6
	surface.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.86, 0.86)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.IndieFlower
	label.TextColor3 = ink or INK
	label.TextScaled = true
	label.TextWrapped = true
	label.Text = words
	label.Parent = surface
	surface.Parent = part
end

return writeByHand
