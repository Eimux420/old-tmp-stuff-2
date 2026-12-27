--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const EconomyClientService = require("../SystemPackage/EconomyClientService")
const EconomySharedService = require("../SystemPackage/EconomySharedService")
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const MoneyRules = require("../SystemPackage/MoneyRules")
const Picture = require("@game/ServerScriptService/Modules/Shared/Look/Picture")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The player's money, on a pay envelope at the top right. It shows for a while when it changes,
	and all the time at a counter, where they think about what to buy.
]]
local Module = {}

-- Seconds that it stays after a change, and that the change itself does
const STAYS, CHANGE_STAYS = 6, 3
-- Studs from the middle of a counter
const NEAR = 16
const LOOKS_A_SECOND = 4

-- In pixels. It is as high as Roblox's bar, and a little higher than its place.
const HEIGHT = 56
const SIZE = Sheet.sizeOf("Envelope")
const TURN = 2

const cash = source(nil :: number?)
const change = source(0)
const isNear = source(false)
const isFresh = source(false)

local changedAt = 0

local function isAtCounter(): boolean
	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	if root == nil then
		return false
	end
	for _, counter in CollectionService:GetTagged(EconomySharedService.CounterTag) do
		if
			counter:IsA("Attachment")
			and (counter.WorldPosition - root.Position).Magnitude < NEAR
		then
			return true
		end
	end
	return false
end

local function look()
	local age = os.clock() - changedAt
	if age > CHANGE_STAYS then
		change(0)
	end
	isFresh(age <= STAYS)
	isNear(isAtCounter())
end

local function hasChange(): boolean
	return change() ~= 0
end

local function line(name: string, font: Enum.Font, size: number, text: () -> string): Instance
	return create("TextLabel")({
		Name = name,
		LayoutOrder = if name == "Main" then 1 else 2,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Font = font,
		Text = text,
		TextColor3 = Theme.Ink,
		TextSize = size,
		Visible = function()
			return text() ~= ""
		end,
	} :: any)
end

-- The change is what is new, so it stands in large while it is there.
local function mainWords(): string
	local amount = change()
	if amount == 0 then
		return MoneyRules.words(cash() or 0)
	end
	return `{if amount > 0 then "+" else "-"}{MoneyRules.words(math.abs(amount))}`
end

local function smallWords(): string
	return if hasChange() then `now {MoneyRules.words(cash() or 0)}` else ""
end

local function isShown(): boolean
	return cash() ~= nil and (isFresh() or isNear())
end

local function view(): Instance
	return create("Frame")({
		Name = "Cash",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = isShown,
		create("Frame")({
			Name = "Envelope",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(HEIGHT * SIZE.X / SIZE.Y, HEIGHT),
			BackgroundTransparency = 1,
			Rotation = TURN,
			Picture.picture("Envelope"),
			create("Frame")({
				Name = "Words",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				create("UIListLayout")({
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				line("Main", Theme.Marker, 23, mainWords),
				line("Small", Theme.Hand, 17, smallWords),
			} :: any),
		} :: any),
	} :: any)
end

function Module:Init()
	EconomyClientService.CashChanged:Connect(function(new: number, difference: number)
		changedAt = os.clock()
		cash(new)
		change(difference)
		isFresh(true)
	end)
end

function Module:Start()
	HudClientService:Fill("Money", view, isShown)
	SchedulerSharedService:Every("MoneyView", LOOKS_A_SECOND, look)
end

return Module
