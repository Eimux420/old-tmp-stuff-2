--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const BackpackClientService = require("../SystemPackage/BackpackClientService")
const BackpackButton = require("@self/BackpackButton")
const FoodButton = require("@self/FoodButton")
const FoodCatalog = require("../SystemPackage/FoodCatalog")
const OneTap = require("@self/OneTap")
const OpenBackpack = require("@self/OpenBackpack")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const VehicleClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The button Bag, which stands beside View, and the open backpack with the food that
	the player has with them. One tap on a food eats it. The bag stands at the side
	and stops nobody from walking.

	While the player is hungry, the button is the food itself, and one tap eats it. It
	is in a seat as well, where there is no bag.
]]
local Module = {}

const NAME = "Backpack"
-- View has the corner itself, and is this wide.
const VIEW_WIDTH = 92
const BUTTON_RIGHT = Theme.Edge + VIEW_WIDTH + Theme.Gap
const OPEN_RIGHT = BUTTON_RIGHT + BackpackButton.Size.X + 2 * Theme.Gap
-- On a phone the warning "Mirja sells food" would lie on the food itself. The closed bag
-- lies under a warning, because a small phone has no other place for a long one.
const OVER_WARNINGS, UNDER_WARNINGS = 41, 39
const KEYS = { Key = Enum.KeyCode.B, PadKey = Enum.KeyCode.DPadLeft }
-- On a gamepad the left one switches a car's lights.
const SEAT_KEYS = { Key = Enum.KeyCode.B, PadKey = Enum.KeyCode.DPadRight }

const isOpen = source(false)
const isOnFoot = source(false)
const isSitting = source(false)

-- What the button eats, or nil while it is the bag's
local function foodNow(): FoodCatalog.Food?
	return if isOpen() then nil else OneTap.food()
end

-- The big button gives way to the list for as long as it is open, and to the food.
local function keepButtonOff(listed: GuiObject)
	local function tell()
		local corner = Vector2.zero
		if isOpen() then
			corner = listed.AbsoluteSize / Screen.scale() + Vector2.new(OPEN_RIGHT, Theme.Edge)
		elseif isOnFoot() and foodNow() then
			corner = FoodButton.size(false) + Vector2.new(BUTTON_RIGHT, Theme.Edge)
		end
		local gap = if corner == Vector2.zero then 0 else Theme.Gap
		UseClientService:KeepOff(corner + Vector2.new(gap, gap))
	end
	Vide.effect(tell)
	Vide.cleanup(listed:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		Vide.untrack(tell)
	end))
end

-- A gamepad needs one that is chosen, and goes back to the game afterwards.
local function chooseOn(listed: GuiObject)
	Vide.effect(function()
		local count = #BackpackClientService.Contents()
		if isOpen() and Screen.isGamepad() and count > 0 then
			task.defer(function()
				local chosen = GuiService.SelectedObject
				local isGood = chosen and chosen:IsDescendantOf(listed) and chosen.Visible
				if isOpen() and not isGood then
					GuiService:Select(listed)
				end
			end)
			return
		end
		local chosen = GuiService.SelectedObject
		if chosen and chosen:IsDescendantOf(listed) then
			GuiService.SelectedObject = nil
		end
	end)
end

-- Eats, or opens the bag and closes it again
local function press()
	const food = foodNow()
	if food then
		OneTap.eat(food)
	elseif isOnFoot() then
		isOpen(not isOpen())
	end
end

local function addKeys(
	name: string,
	keys: { Key: Enum.KeyCode, PadKey: Enum.KeyCode },
	states: { StateRules.State }
)
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = 500
	context.Parent = ReplicatedStorage
	local action = Instance.new("InputAction")
	action.Name = "Press"
	action.Type = Enum.InputActionType.Bool
	for _, key in { keys.Key, keys.PadKey } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	action.Pressed:Connect(press)
	UseClientService:AddKeys(context, states)
end

-- The food on foot, in the place of the bag's button, or in a seat, beside the seat's own
local function foodButton(isInSeat: boolean): () -> any
	const isHere = if isInSeat then isSitting else isOnFoot
	return Vide.show(function(): FoodCatalog.Food?
		return if isHere() then foodNow() else nil
	end, function(food)
		return FoodButton.foodButton({
			Position = function()
				const free = if isInSeat then VehicleClientService:GetFreePlace() else nil
				const at = free or Vector2.new(BUTTON_RIGHT, Theme.Edge)
				return UDim2.new(1, -at.X, 0, at.Y)
			end,
			IsInSeat = isInSeat,
			Keys = if isInSeat then SEAT_KEYS else KEYS,
			Food = food,
			Press = press,
		})
	end) :: any
end

function Module:Start()
	local function onState()
		local state = UseClientService:GetState()
		isOnFoot(state == "Walking" or state == "Carrying")
		isSitting(state == "Sitting")
		if not isOnFoot() then
			isOpen(false)
		end
	end
	UseClientService.StateChanged:Connect(onState)
	onState()
	addKeys(NAME, KEYS, { "Walking", "Carrying" })
	addKeys("FoodInSeat", SEAT_KEYS, { "Sitting" })
	Vide.mount(function()
		local listed = OpenBackpack.openBackpack(UDim2.new(1, -OPEN_RIGHT, 0, Theme.Edge), isOpen)
		chooseOn(listed)
		keepButtonOff(listed)
		OneTap.forgetBites()
		return create("ScreenGui")({
			Name = NAME,
			ResetOnSpawn = false,
			DisplayOrder = function()
				return if isOpen() or foodNow() then OVER_WARNINGS else UNDER_WARNINGS
			end,
			Enabled = function()
				return isOnFoot() or isSitting()
			end,
			create("UIScale")({ Scale = Screen.scale }),
			BackpackButton.backpackButton({
				Position = UDim2.new(1, -BUTTON_RIGHT, 0, Theme.Edge),
				Keys = KEYS,
				IsShown = function()
					return isOnFoot() and foodNow() == nil
				end,
				IsOpen = isOpen,
				Press = press,
			}),
			foodButton(false),
			foodButton(true),
			listed,
		} :: any)
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))
end

return Module
