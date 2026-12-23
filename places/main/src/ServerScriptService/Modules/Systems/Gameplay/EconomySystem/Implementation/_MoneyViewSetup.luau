--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const EconomyClientService = require("../SystemPackage/EconomyClientService")
const EconomySharedService = require("../SystemPackage/EconomySharedService")
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const MoneyRules = require("../SystemPackage/MoneyRules")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The player's money, at the top right. It shows for a while when it changes,
	and all the time at a counter, where they think about what to buy.
]]
local Module = {}

-- Seconds that it stays after a change, and that the change itself does
const STAYS, CHANGE_STAYS = 6, 3
-- Studs from the middle of a counter
const NEAR = 16
const LOOKS_A_SECOND = 4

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

local function view(): Instance
	return create("Frame")({
		Name = "Cash",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = function()
			return Screen.seeThrough(Theme.PanelTransparency)
		end,
		Visible = function()
			return cash() ~= nil and (isFresh() or isNear())
		end,
		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("TextLabel")({
			Name = "Now",
			Size = function()
				return UDim2.fromScale(1, if hasChange() then 0.6 else 1)
			end,
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			Text = function()
				return MoneyRules.words(cash() or 0)
			end,
			TextColor3 = Theme.Words,
			TextSize = 20,
		}),
		create("TextLabel")({
			Name = "Change",
			Position = UDim2.fromScale(0, 0.55),
			Size = UDim2.fromScale(1, 0.4),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			Text = function()
				local amount = change()
				local sign = if amount > 0 then "+" else "−"
				return `{sign} {MoneyRules.words(math.abs(amount))}`
			end,
			TextColor3 = function()
				return if change() > 0 then Theme.Green else Theme.Amber
			end,
			TextSize = 15,
			Visible = hasChange,
		}),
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
	HudClientService:Fill("Money", view)
	SchedulerSharedService:Every("MoneyView", LOOKS_A_SECOND, look)
end

return Module
