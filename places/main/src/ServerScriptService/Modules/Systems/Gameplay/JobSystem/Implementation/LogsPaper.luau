--!strict

const Jobs = require("@game/ServerScriptService/Modules/Shared/Data/Jobs")
const Shapes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Shapes")

--[[
	The paper about the logs on Mirja's job board, in her own hand. Its button is on it.
]]
local Module = {}

const SIZE = Vector3.new(1.7, 1.9, 0.1)
-- From the middle of the board, where the button of the letters is. Halvor's notes hang at
-- the two ends (NotePapers).
const PLACE = CFrame.new(1.2, -1.4, -0.45) * CFrame.Angles(0, 0, math.rad(-3))
const PAPER = Color3.fromRGB(244, 238, 214)
const INK = Color3.fromRGB(120, 34, 40)
const PIXELS = 60

const WORDS = {
	"LOGS for my shop",
	`{Jobs.Logs.Count} a day, {Jobs.Logs.PayEach} D each`,
	"First the letters!",
	"Mirja",
}

local function write(paper: Part)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS
	surface.LightInfluence = 0.6
	surface.MaxDistance = 80
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.88, 0.88)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.IndieFlower
	label.TextColor3 = INK
	label.TextScaled = true
	label.TextWrapped = true
	label.Text = table.concat(WORDS, "\n")
	label.Parent = surface
	surface.Parent = paper
end

--[[
	Pins it on the board, and gives it.
]]
function Module.hang(board: BasePart): Part
	local paper = Shapes.box(board, "LogsPaper", SIZE, board.CFrame * PLACE, PAPER)
	paper.CanCollide = false
	paper.CastShadow = false
	write(paper)
	return paper
end

return Module
