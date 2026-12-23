--!strict

const Players = game:GetService("Players")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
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

const WIDTH = 230
const MARGIN = 12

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

type LineSpec = { Name: string, Order: number, Font: Enum.Font, Colour: Color3, Text: () -> string }

local function line(spec: LineSpec): Instance
	return create("TextLabel")({
		Name = spec.Name,
		LayoutOrder = spec.Order,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		Font = spec.Font,
		TextSize = 16,
		TextColor3 = spec.Colour,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = spec.Text,
	} :: any)
end

--[[
	The card, at the left beside the thermometer and the bread. It takes no taps.
]]
function Module.view(): Instance
	const side = UDim.new(0, MARGIN)
	return create("Frame")({
		Name = "HalvorsCard",
		Position = UDim2.fromOffset(Theme.NeedsWidth, Theme.Edge),
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromOffset(WIDTH, 0),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = function()
			return Screen.seeThrough(0.1)
		end,
		Visible = function()
			return linesNow() ~= nil
		end,
		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIPadding")({
			PaddingLeft = side,
			PaddingRight = side,
			PaddingTop = side,
			PaddingBottom = side,
		}),
		create("UIListLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Theme.Gap),
		}),
		line({
			Name = "Title",
			Order = 1,
			Font = Theme.Bold,
			Colour = Theme.Yellow,
			Text = function()
				local partType = HudState.CardOf()
				return if partType == ""
					then ""
					else `Halvor: {PartSharedService:PartName(partType)}`
			end,
		}),
		line({
			Name = "Words",
			Order = 2,
			Font = Theme.Plain,
			Colour = Theme.Words,
			Text = function()
				return table.concat(linesNow() or {}, "\n")
			end,
		}),
	} :: any)
end

return Module
