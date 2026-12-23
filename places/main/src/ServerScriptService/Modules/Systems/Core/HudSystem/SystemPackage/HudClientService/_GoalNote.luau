--!strict

const TweenService = game:GetService("TweenService")

const Page = require("@game/ServerScriptService/Modules/Shared/Look/Page")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	What to do next, on a small page of Halvor's notepad with a box to tick. A new
	goal is large for a moment.
]]
local Module = {}

const SIZE = Page.SmallSize
const TURN = -1
-- On a screen that is not in somebody's hands it is larger.
const SCALE = 1.25
-- A phone's bar can have less room than the page is wide.
const LEAST_SCALE = 0.5
-- How large a new one is. A phone has the bars and the money right beside it.
const NEW_SCALE, NEW_ON_PHONE, NEW_SECONDS = 1.4, 1.1, 3
const GROW = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
const SHRINK = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

-- Where the box and the words are on the page. A red line is between them.
const BOX, BOX_AT = 15, Vector2.new(17, 33)
const WORDS_LEFT, WORDS_TOP, WORDS_HEIGHT = 40, 14, 38
const WORDS_SIZE, LEAST_WORDS_SIZE = 23, 14

--[[
	How large the page is in a bar with this much room for it, in pixels.
]]
function Module.scaleIn(room: number, isPhone: boolean, scale: number): number
	local wanted = if isPhone then 1 else SCALE * scale
	return math.clamp(room / SIZE.X, LEAST_SCALE, wanted)
end

--[[
	A component. It hangs from the top of its parent, in the middle.
]]
function Module.goalNote(goal: () -> string?): Instance
	const room = source(SIZE.X)
	const newScale = Instance.new("UIScale")

	-- The goal is read many times, and only another one is new.
	const words = Vide.derive(function()
		return goal() or ""
	end)
	Vide.effect(function()
		if words() == "" or Vide.untrack(Screen.isCalm) then
			return
		end
		local large = if Vide.untrack(Screen.isPhone) then NEW_ON_PHONE else NEW_SCALE
		TweenService:Create(newScale, GROW, { Scale = large }):Play()
		local shrink = task.delay(NEW_SECONDS, function()
			TweenService:Create(newScale, SHRINK, { Scale = 1 }):Play()
		end)
		Vide.cleanup(function()
			-- It may be over already.
			pcall(task.cancel, shrink)
		end)
	end)

	return create("Frame")({
		Name = "Goal",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = function()
			return words() ~= ""
		end,
		Vide.changed("AbsoluteSize", function(size: Vector2)
			room(size.X)
		end),
		create("Frame")({
			Name = "Place",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(SIZE.X, SIZE.Y),
			BackgroundTransparency = 1,
			create("UIScale")({
				Scale = function()
					return Module.scaleIn(room(), Screen.isPhone(), Screen.scale())
				end,
			}),
			create("Frame")({
				Name = "Note",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Rotation = TURN,
				newScale :: Instance,
				Page.page(true),
				create("Frame")({
					Name = "Box",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(BOX_AT.X, BOX_AT.Y),
					Size = UDim2.fromOffset(BOX, BOX),
					BackgroundTransparency = 1,
					create("UIStroke")({ Thickness = 2, Color = Theme.PenBlue }),
				}),
				create("TextLabel")({
					Name = "Words",
					Position = UDim2.fromOffset(WORDS_LEFT, WORDS_TOP),
					Size = UDim2.new(1, -WORDS_LEFT - 6, 0, WORDS_HEIGHT),
					BackgroundTransparency = 1,
					Font = Theme.Hand,
					Text = words,
					TextColor3 = Theme.PenBlue,
					TextScaled = true,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					create("UITextSizeConstraint")({
						MaxTextSize = WORDS_SIZE,
						MinTextSize = LEAST_WORDS_SIZE,
					}),
				} :: any),
			} :: any),
		} :: any),
	} :: any)
end

return Module
