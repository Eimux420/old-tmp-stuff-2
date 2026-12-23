--!strict

const Players = game:GetService("Players")

const Page = require("@game/ServerScriptService/Modules/Shared/Look/Page")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FitRules = require("../FitRules")
const HudState = require("./_HudState")
const PartSharedService = require("../PartSharedService")

const create = Vide.create

--[[
	Halvor's card for a part in the hands that the player has never fitted
	(file 01, section 5.4): where it goes, what goes first, and its bolts.
]]
local Module = {}

-- How much larger the card is than a page of the notepad, and the size of the
-- writing on it
const SCALE, WRITING = 1.1, 16
const TURN = -1.5

--[[
	The lines on the card, or nil when there is none for this kind of part.
	fits is how often the player has fitted one.
]]
function Module.lines(partType: string, fits: number): { string }?
	local advice = PartSharedService:AdviceOn(partType)
	if advice == nil or fits > 0 then
		return nil
	end
	local lines = { advice.Where }
	if advice.First then
		table.insert(lines, `First: {string.lower(advice.First)}.`)
	end
	local bolts = FitRules.boltCount(partType)
	table.insert(lines, if bolts == 0 then "It has no bolts." else `Then turn its {bolts} bolts.`)
	return lines
end

local function linesNow(): { string }?
	-- CardOf changes with every part that is taken, so this is up to date.
	local partType = HudState.CardOf()
	if HudState.Mode() ~= "Carrying" or partType == "" then
		return nil
	end
	return Module.lines(partType, PartSharedService:FitsOf(Players.LocalPlayer, partType))
end

--[[
	The card, at the left beside the thermometer and the bread. It takes no taps.
]]
function Module.view(): Instance
	return create("Frame")({
		Name = "HalvorsCard",
		Position = UDim2.fromOffset(Theme.NeedsWidth, Theme.Edge),
		Size = UDim2.fromOffset(SCALE * Page.Size.X, SCALE * Page.Size.Y),
		BackgroundTransparency = 1,
		Rotation = TURN,
		Visible = function()
			return linesNow() ~= nil
		end,
		create("Frame")({
			Name = "Page",
			Size = UDim2.fromOffset(Page.Size.X, Page.Size.Y),
			BackgroundTransparency = 1,
			create("UIScale")({ Scale = SCALE }),
			Page.page(),
			create("TextLabel")({
				Name = "Title",
				Position = UDim2.fromOffset(38, 18),
				Size = UDim2.new(1, -44, 0, 22),
				BackgroundTransparency = 1,
				Font = Theme.Marker,
				Text = function()
					local partType = HudState.CardOf()
					return if partType == "" then "" else PartSharedService:PartName(partType)
				end,
				TextColor3 = Theme.PenBlue,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				create("UITextSizeConstraint")({ MaxTextSize = 17 }),
			} :: any),
			Page.writing(function()
				return table.concat(linesNow() or {}, " ")
			end, WRITING, 2),
		} :: any),
	} :: any)
end

return Module
