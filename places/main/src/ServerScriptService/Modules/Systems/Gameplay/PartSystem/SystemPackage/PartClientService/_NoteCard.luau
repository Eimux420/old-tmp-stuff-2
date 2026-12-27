--!strict

const Players = game:GetService("Players")

const NeedLooks = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/NeedLooks"
)
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Page = require("@game/ServerScriptService/Modules/Shared/Look/Page")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FitRules = require("../FitRules")
const HudState = require("./_HudState")
const PartSharedService = require("../PartSharedService")

const create = Vide.create

--[[
	Halvor's card for a part in the hands that the player has never fitted
	(file 01, section 5.4): where it goes, what goes first, and its bolts. For a
	broken part it is the paper tag that he hung on it, and there every time.
]]
local Module = {}

-- How much larger the card is than a page of the notepad, and the size of the
-- writing on it
const SCALE, WRITING = 1.1, 16
-- On a phone it is smaller, but not so small that nobody can read it.
const LEAST_SCALE = 0.75
-- On a phone the goal's page is over it, and the button for the notes hangs from
-- that page, this far under Roblox's bar.
const UNDER_NOTES = 34
-- Under the big button of UseSystem, which floats over the thing in the middle
const UNDER_BUTTON = 2
const TURN = -1.5
-- The cross for a broken part stands in the margin, beside the name.
const CROSS, CROSS_AT = 22, UDim2.fromOffset(9, 18)

--[[
	The lines on the card, or nil when there is none for this kind of part.
	fits is how often the player has fitted one.
]]
function Module.lines(partType: string, fits: number, isBroken: boolean?): { string }?
	if isBroken then
		return { PartSharedService:WhyBroken(partType) }
	end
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

--[[
	Whether the card gives way to the car. On a phone it lies over the middle of the screen,
	so it would hide the place where the part goes, and the big button says the rest there.
	The tag on a broken part stays, because nobody should miss that one.
]]
function Module.givesWay(isAtPlace: boolean, isPhone: boolean, isBroken: boolean): boolean
	return isAtPlace and isPhone and not isBroken
end

local function linesNow(): { string }?
	-- CardOf changes with every part that is taken, so this is up to date.
	local partType = HudState.CardOf()
	if HudState.Mode() ~= "Carrying" or partType == "" then
		return nil
	end
	local fits = PartSharedService:FitsOf(Players.LocalPlayer, partType)
	return Module.lines(partType, fits, HudState.IsCardBroken())
end

--[[
	Where the card's top left corner is on a view of this size in units, under
	Roblox's bar, and how large it is. It stands beside the thermometer and the bread,
	and ends left of the middle.
]]
function Module.placeIn(view: Vector2, isTouch: boolean): (Vector2, number)
	const left = Theme.NeedsWidth * NeedLooks.scale(view.Y, isTouch)
	const top = if Screen.isPhoneSize(view) then UNDER_NOTES else Theme.Edge
	const room = view.X / 2 - Theme.Gap - left
	return Vector2.new(left, top), math.clamp(room / Page.Size.X, LEAST_SCALE, SCALE)
end

local function placeNow(): (Vector2, number)
	return Module.placeIn(Screen.view() / Screen.scale(), Screen.isTouch())
end

local function card(): Instance
	return create("Frame")({
		Name = "HalvorsCard",
		Position = function()
			const corner = placeNow()
			return UDim2.fromOffset(corner.X, corner.Y)
		end,
		Size = function()
			const _, scale = placeNow()
			return UDim2.fromOffset(scale * Page.Size.X, scale * Page.Size.Y)
		end,
		BackgroundTransparency = 1,
		Rotation = TURN,
		Visible = function()
			const isBroken = HudState.IsCardBroken()
			return linesNow() ~= nil
				and not Module.givesWay(HudState.IsAtPlace(), Screen.isPhone(), isBroken)
		end,
		create("Frame")({
			Name = "Page",
			Size = UDim2.fromOffset(Page.Size.X, Page.Size.Y),
			BackgroundTransparency = 1,
			create("UIScale")({
				Scale = function()
					const _, scale = placeNow()
					return scale
				end,
			}),
			Page.page(),
			create("TextLabel")({
				Name = "Title",
				Position = UDim2.fromOffset(38, 18),
				Size = UDim2.new(1, -44, 0, 22),
				BackgroundTransparency = 1,
				Font = Theme.Marker,
				Text = function()
					local partType = HudState.CardOf()
					return if partType == ""
						then ""
						else PartSharedService:PartName(partType, HudState.IsCardBroken())
				end,
				TextColor3 = Theme.PenBlue,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				create("UITextSizeConstraint")({ MaxTextSize = 17 }),
			} :: any),
			create("Frame")({
				Name = "Broken",
				Position = CROSS_AT,
				Size = UDim2.fromOffset(CROSS, CROSS),
				BackgroundTransparency = 1,
				Visible = HudState.IsCardBroken,
				Icon.icon({
					Icon = function()
						return "Cross"
					end,
					Colour = function()
						return Theme.RedPen
					end,
					Size = CROSS,
				}),
			} :: any),
			Page.writing(function()
				return table.concat(linesNow() or {}, " ")
			end, WRITING, 2),
		} :: any),
	} :: any)
end

--[[
	The card in a ScreenGui of its own. It takes no taps. onCard hears which one it
	is, for what has to stay off it.
]]
function Module.view(onCard: (card: GuiObject) -> ()): Instance
	const note = card()
	onCard(note :: GuiObject)
	return create("ScreenGui")({
		Name = "PartNote",
		DisplayOrder = UNDER_BUTTON,
		create("UIScale")({ Scale = Screen.scale }),
		note,
	} :: any)
end

return Module
