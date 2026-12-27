--!strict

const Lighting = game:GetService("Lighting")
const Players = game:GetService("Players")

const EngineClientService = require("../../SystemPackage/EngineClientService")
const FrostPatches = require("./FrostPatches")
const Heater = require("../Heater")
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const WindscreenRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/WindscreenRules"
)

const create, derive, source, spring = Vide.create, Vide.derive, Vide.source, Vide.spring

type Engine = EngineClientService.Engine
type Follower = EngineClientService.Follower
-- Out of a seat, or from behind the van
type View = "Seat" | "Chase"

-- A puff that is on every device already, so nothing has to be uploaded
const PUFF = "rbxasset://textures/particles/smoke_main.dds"
const MIDDLE = Vector2.new(0.5, 0.5)
const PIXELS_PER_STUD = 100

-- Where the driver and the passenger look through the windscreen, and where
-- somebody does who sees the van from behind, as parts of the width. Then how wide
-- each view stays.
const SEAT_EYES, SEAT_WIDE = { 0.17, 0.84 }, 0.22
const CHASE_EYES, CHASE_WIDE = { 0.5 }, 0.4
-- How thick the frost is before a camera behind the van, where no glass is
const CHASE_STRENGTH = 0.6
-- Ice is as bright as the sky behind it. The light of the world would make it as dark
-- as the inside of the van, so it gets the light of the sky by hand. The picture is
-- grey, which only the frost on the glass can make up for.
const SKY_LIGHT, GLASS_BRIGHTNESS = 1.45, 1.35
const LIGHT_STEPS = 24
-- Studs from the seat to the camera, from which on it isn't in the van
const INSIDE = 8

-- Seconds that a change takes to show, and the steps between clear and covered
const SOFTNESS = 1.5
const STEPS = 300

const WARNING = "windscreen"
-- A small phone shows only the first sentence, so that one says what to do. With the
-- heater up already, its button would turn it down again.
const HINT = "Ice: turn the heater up. It melts once the engine is warm."
const HINT_WITH_HEATER = "The ice melts soon. The engine has to get warm first."
const HINT_SECONDS = 8
-- The share of covered glass from which on a driver hears what helps
const HINT_FROM = 0.2
-- Seconds that the engine runs before they do. The button for the heater is there by
-- then, and a tank that is almost empty has said so.
const HINT_AFTER = 1

local Module = {}

--[[
	What a driver of this van reads who sits behind ice.
]]
function Module.hint(model: Model): string
	return if Heater.isHigh(model) then HINT_WITH_HEATER else HINT
end

-- Which way this player looks out of the van, or nil while they don't sit in it
local function readView(model: Model): View?
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	-- Roblox sometimes leaves SeatPart set after somebody got up.
	local seat = if humanoid and humanoid.Sit then humanoid.SeatPart else nil
	local camera = workspace.CurrentCamera
	if not (seat and camera and seat:IsDescendantOf(model)) then
		return nil
	end
	local distance = (camera.CFrame.Position - seat.Position).Magnitude
	return if distance < INSIDE then "Seat" else "Chase"
end

-- Follows a goal softly, in steps too small to see. A spring alone goes on and on
-- after its goal is reached, and would redraw all the patches every frame.
local function soft(goal: () -> number): () -> number
	local smooth = spring(goal, SOFTNESS)
	return derive(function()
		return math.round(smooth() * STEPS) / STEPS
	end)
end

local function ice(
	eyes: { number },
	wide: number,
	thickness: number,
	cover: () -> number,
	colour: () -> Color3
): { Instance }
	local images = {}
	for index, patch in FrostPatches.place(eyes, wide, WindscreenRules.Most) do
		local strength = derive(function()
			return thickness * FrostPatches.strength(patch, cover())
		end)
		images[index] = create("ImageLabel")({
			Name = "Ice",
			AnchorPoint = MIDDLE,
			Position = UDim2.fromScale(patch.X, patch.Y),
			Size = UDim2.fromScale(patch.Size, patch.Size),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			Rotation = patch.Turn,
			BackgroundTransparency = 1,
			Image = PUFF,
			ImageColor3 = colour,
			ImageTransparency = function()
				return 1 - strength()
			end,
			Visible = function()
				return strength() > 0
			end,
		} :: any)
	end
	return images
end

local function onGlass(pane: BasePart, cover: () -> number, light: () -> Color3): Instance
	return create("SurfaceGui")({
		Name = "WindscreenFrost",
		Adornee = pane,
		Face = Enum.NormalId.Back,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = PIXELS_PER_STUD,
		LightInfluence = 0,
		Brightness = GLASS_BRIGHTNESS,
		-- A finger or a mouse that looks around starts on it.
		Active = false,
		ResetOnSpawn = false,
		ice(SEAT_EYES, SEAT_WIDE, 1, soft(cover), light),
	} :: any)
end

local function onScreen(cover: () -> number, light: () -> Color3): Instance
	return create("ScreenGui")({
		Name = "WindscreenFrost",
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		-- Under every button and word
		DisplayOrder = -10,
		ice(CHASE_EYES, CHASE_WIDE, CHASE_STRENGTH, soft(cover), light),
	} :: any)
end

-- The light of the sky on white ice, in so few steps that dawn doesn't redraw the
-- patches all the time
local function readLight(): Color3
	local sky = Lighting.OutdoorAmbient
	local function step(part: number): number
		return math.min(math.round(part * SKY_LIGHT * LIGHT_STEPS) / LIGHT_STEPS, 1)
	end
	return Color3.new(step(sky.R), step(sky.G), step(sky.B))
end

--[[
	Shows whoever sits in this van the frost on its windscreen, on the glass or, from
	behind the van, thinner on their screen. A driver hears once what helps, each
	time they start the engine behind it.
]]
function Module.new(engine: Engine): Follower
	local model = engine.Model
	local cover = source(0)
	local light = source(Color3.new(1, 1, 1))
	local shown: View? = nil
	local unmount: (() -> ())? = nil
	local hasSaid = false

	local function show(view: View?)
		if unmount then
			unmount()
			unmount = nil
		end
		shown = nil
		-- A van can reach the device in parts.
		local pane = model:FindFirstChild("FrostPane")
		if view == nil or (view == "Seat" and not pane) then
			return
		end
		shown = view
		unmount = Vide.mount(function()
			local gui = if view == "Seat"
				then onGlass(pane :: BasePart, cover, light)
				else onScreen(cover, light)
			-- Unmounting alone would leave it in the PlayerGui.
			Vide.cleanup(gui)
			return gui
		end, Players.LocalPlayer:WaitForChild("PlayerGui"))
	end

	return {
		Step = function()
			local now = model:GetAttribute(WindscreenRules.Attribute)
			local covered = if typeof(now) == "number" then now else 0
			cover(covered)
			if covered > 0 or shown then
				light(readLight())
				local view: View? = readView(model)
				if view ~= shown then
					show(view)
				end
			end
			local state = engine.State
			if not engine.IsDriven then
				hasSaid = false
			elseif
				covered >= HINT_FROM
				and not hasSaid
				and state.Phase == "Running"
				and state.RunTime >= HINT_AFTER
				and not HudClientService:HasWarning()
			then
				hasSaid = true
				HudClientService:Warn(WARNING, "Frozen", Module.hint(model), HINT_SECONDS)
			end
		end,
		Destroy = function()
			show(nil)
		end,
	}
end

return Module
