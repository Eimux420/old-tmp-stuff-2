--!strict

const TweenService = game:GetService("TweenService")

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const NeedLooks = require("../../SystemPackage/NeedLooks")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SheetLoad = require("@game/ServerScriptService/Modules/Shared/Look/SheetLoad")
const SurvivalClientService = require("../../SystemPackage/SurvivalClientService")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const PULSE = TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
const LARGEST = 1.2
-- What stands there until the picture has loaded
const PLAIN = Color3.fromRGB(176, 121, 66)
-- What is eaten stays as a dark shape. Without it the last crumbs don't look like bread.
const EATEN, EATEN_SEE_THROUGH = Color3.fromRGB(28, 28, 30), 0.5
-- The red scrap for a player who walks slower
const SIGN, BOWL, SIGN_TURN = 24, 17, 6

-- Grows and shrinks what it stands in for as long as the player is hungry.
local function pulse(): Instance
	local scale = Instance.new("UIScale")
	local tween = TweenService:Create(scale, PULSE, { Scale = LARGEST })
	Vide.cleanup(function()
		tween:Destroy()
	end)
	Vide.effect(function()
		if SurvivalClientService.HungerStage() ~= "Fed" and not Screen.isCalm() then
			tween:Play()
		else
			tween:Cancel()
			scale.Scale = 1
		end
	end)
	return scale
end

-- It stays for as long as they are starving, also for who asked for less motion.
local function starvingSign(): Instance
	return create("Frame")({
		Name = "Starving",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 6, 1, 6),
		Size = UDim2.fromOffset(SIGN, SIGN),
		BackgroundTransparency = 1,
		Rotation = SIGN_TURN,
		ZIndex = 2,
		Visible = function()
			return SurvivalClientService.HungerStage() == "Starving"
		end,
		Tape.tape({
			Kind = function()
				return "Red" :: Tape.Kind
			end,
			IsSquare = true,
		}),
		create("Frame")({
			Name = "Middle",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(BOWL, BOWL),
			BackgroundTransparency = 1,
			Icon.icon({
				Icon = function()
					return "Bowl"
				end,
				Colour = function()
					return Tape.wordsOn("Red")
				end,
				Size = BOWL,
			}),
		} :: any),
	} :: any)
end

--[[
	A component, the slice of bread that shows how full the player is. There is
	less and less of it, it pulses once they should eat, and a red scrap says that
	they are starving. It fills its parent.
]]
return function(): Instance
	local function slice(): Sheet.Name
		return NeedLooks.slice(SurvivalClientService.Hunger() or 100)
	end
	local function shown(property: string): () -> unknown
		return function()
			return Sheet.show(slice())[property]
		end
	end
	return create("Frame")({
		Name = "Bread",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		create("Frame")({
			Name = "Slice",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			pulse(),
			create("ImageLabel")({
				Name = "Eaten",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageColor3 = EATEN,
				ImageTransparency = EATEN_SEE_THROUGH,
				Visible = function()
					return slice() ~= NeedLooks.Whole
				end,
				Sheet.show(NeedLooks.Whole),
			} :: any),
			create("ImageLabel")({
				Name = "Rest",
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
				BackgroundColor3 = PLAIN,
				BackgroundTransparency = SheetLoad.plain,
				BorderSizePixel = 0,
				Image = Sheet.Image,
				ImageRectOffset = shown("ImageRectOffset"),
				ImageRectSize = shown("ImageRectSize"),
			} :: any),
		} :: any),
		starvingSign(),
	} :: any)
end
