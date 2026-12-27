--!strict

const FrostRules = require("../../SystemPackage/FrostRules")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, derive, source, spring = Vide.create, Vide.derive, Vide.source, Vide.spring

const ICE = Color3.fromRGB(226, 243, 255)
const DEEP_COLD = Color3.fromRGB(96, 156, 214)

-- The needles of ice on each side of the screen, with the same places every
-- time. They are drawn, because a picture would have to be uploaded.
const NEEDLES = 26
const SEED = 7
-- How far the longest ones reach, as a part of the screen's short side
const LONGEST = 0.3
-- How far the haze of the frost and the warm glow reach, as a part of the screen. The
-- glow is only a rim: amber over blue snow and grey walls looks dirty.
const HAZE_REACH, GLOW_REACH = 0.32, 0.14
-- The frost above which the whole screen turns blue
const BLUE_FROM = 0.75
const GLOW = 0.2
const LOOKS_A_SECOND = 4
-- Seconds that a change takes to show, and the steps between none and all
const SOFTNESS = 1.5
const STEPS = 200

type Side = {
	Anchor: Vector2,
	Turn: number,
	At: (part: number) -> UDim2,
	Size: (reach: number) -> UDim2,
}

const SIDES: { Side } = {
	{ -- Left
		Anchor = Vector2.new(0, 0.5),
		Turn = 0,
		At = function(part: number)
			return UDim2.fromScale(0, part)
		end,
		Size = function(reach: number)
			return UDim2.fromScale(reach, 1)
		end,
	},
	{ -- Top
		Anchor = Vector2.new(0.5, 0),
		Turn = 90,
		At = function(part: number)
			return UDim2.fromScale(part, 0)
		end,
		Size = function(reach: number)
			return UDim2.fromScale(1, reach)
		end,
	},
	{ -- Right
		Anchor = Vector2.new(1, 0.5),
		Turn = 180,
		At = function(part: number)
			return UDim2.fromScale(1, part)
		end,
		Size = function(reach: number)
			return UDim2.fromScale(reach, 1)
		end,
	},
	{ -- Bottom
		Anchor = Vector2.new(0.5, 1),
		Turn = 270,
		At = function(part: number)
			return UDim2.fromScale(part, 1)
		end,
		Size = function(reach: number)
			return UDim2.fromScale(1, reach)
		end,
	},
}

-- Follows a goal softly, in steps too small to see. A spring alone goes on and on
-- after its goal is reached, and would redraw all the needles every frame.
local function soft(goal: () -> number): () -> number
	local smooth = spring(goal, SOFTNESS)
	return derive(function()
		return math.round(smooth() * STEPS) / STEPS
	end)
end

-- A colour that comes in from all four edges. reach is a part of the screen, and strength
-- is from 0 to 1.
local function haze(name: string, color: Color3, reach: number, strength: () -> number): Instance
	local edges = {}
	for index, side in SIDES do
		edges[index] = create("Frame")({
			AnchorPoint = side.Anchor,
			Position = side.At(0.5),
			Size = side.Size(reach),
			BackgroundColor3 = color,
			BackgroundTransparency = function()
				return 1 - strength()
			end,
			create("UIGradient")({
				Rotation = side.Turn,
				Transparency = NumberSequence.new(0, 1),
			}),
		} :: any)
	end
	return create("Frame")({
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = function()
			return strength() > 0.01
		end,
		edges,
	} :: any)
end

-- One needle, that grows out of its edge as the frost does.
local function needle(side: Side, random: Random, index: number, frost: () -> number): Instance
	local part = (index - random:NextNumber()) / NEEDLES
	local length = LONGEST * random:NextNumber(0.35, 1)
	local lean = random:NextNumber(-38, 38)
	-- Some come early and some late.
	local from = random:NextNumber(0, 0.4)
	return create("Frame")({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = side.At(part),
		Size = function()
			local grown = math.clamp((frost() - from) / (1 - from), 0, 1)
			-- It turns about its middle, so half of it is off the screen.
			return UDim2.new(2 * length * grown, 0, 0, 1 + 3 * grown)
		end,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Rotation = side.Turn + lean,
		BackgroundColor3 = ICE,
		create("UIGradient")({ Transparency = NumberSequence.new(0, 1) }),
	} :: any)
end

local function needles(frost: () -> number): Instance
	local random = Random.new(SEED)
	local all = {}
	for _, side in SIDES do
		for index = 1, NEEDLES do
			table.insert(all, needle(side, random, index, frost))
		end
	end
	return create("Frame")({
		Name = "Needles",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = function()
			return frost() > 0.01
		end,
		all,
	} :: any)
end

--[[
	What the cold does to the whole screen: frost that creeps in from the edges
	and melts again, blue in the deepest cold, and for a moment a warm glow when
	they get warm.
]]
return function(): Instance
	local frost = soft(function()
		return FrostRules.frost(SurvivalClientService.Warmth() or 100)
	end)
	local isGlowing = source(false)
	local glowsNow = FrostRules.newGlow()
	SchedulerSharedService:Every("WarmGlow", LOOKS_A_SECOND, function()
		isGlowing(glowsNow(SurvivalClientService.Change(), os.clock()))
	end)
	local glow = soft(function()
		return if isGlowing() then GLOW else 0
	end)
	return create("ScreenGui")({
		Name = "Frost",
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		-- Under every button and word
		DisplayOrder = -10,
		create("Frame")({
			Name = "Blue",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = DEEP_COLD,
			BackgroundTransparency = function()
				return 1 - 0.25 * math.clamp((frost() - BLUE_FROM) / (1 - BLUE_FROM), 0, 1)
			end,
		}),
		haze("Haze", ICE, HAZE_REACH, function()
			return math.clamp(frost(), 0, 1) * 0.85
		end),
		needles(frost),
		haze("Glow", Theme.Amber, GLOW_REACH, glow),
	} :: any)
end
