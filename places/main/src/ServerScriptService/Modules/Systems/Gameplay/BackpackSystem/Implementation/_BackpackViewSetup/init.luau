--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const BackpackClientService = require("../SystemPackage/BackpackClientService")
const BackpackButton = require("@self/BackpackButton")
const OpenBackpack = require("@self/OpenBackpack")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The button Bag, which stands beside View, and the open backpack with the food that
	the player has with them. One tap on a food eats it. The bag stands at the side
	and stops nobody from walking.
]]
local Module = {}

const NAME = "Backpack"
-- View has the corner itself, and is this wide.
const VIEW_WIDTH = 92
const BUTTON_RIGHT = Theme.Edge + VIEW_WIDTH + Theme.Gap
const OPEN_RIGHT = BUTTON_RIGHT + BackpackButton.Size.X + 2 * Theme.Gap
-- On a phone the warning "Mirja sells food" would lie on the food itself.
const OVER_WARNINGS = 41
const KEYS = { Key = Enum.KeyCode.B, PadKey = Enum.KeyCode.DPadLeft }

const isOpen = source(false)
const isOnFoot = source(false)

-- The big button gives way to the list for as long as it is open.
local function keepButtonOff(listed: GuiObject)
	local function tell()
		local size = listed.AbsoluteSize / Screen.scale()
		local fromRight = OPEN_RIGHT + size.X + Theme.Gap
		local down = Theme.Edge + size.Y + Theme.Gap
		UseClientService:KeepOff(if isOpen() then Vector2.new(fromRight, down) else Vector2.zero)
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

local function turnOver()
	isOpen(not isOpen())
end

local function addKeys()
	local context = Instance.new("InputContext")
	context.Name = NAME
	context.Priority = 500
	context.Parent = ReplicatedStorage
	local action = Instance.new("InputAction")
	action.Name = "OpenBackpack"
	action.Type = Enum.InputActionType.Bool
	for _, key in { KEYS.Key, KEYS.PadKey } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	action.Pressed:Connect(turnOver)
	UseClientService:AddKeys(context, { "Walking", "Carrying" })
end

function Module:Start()
	local function onState()
		local state = UseClientService:GetState()
		isOnFoot(state == "Walking" or state == "Carrying")
		if not isOnFoot() then
			isOpen(false)
		end
	end
	UseClientService.StateChanged:Connect(onState)
	onState()
	addKeys()
	Vide.mount(function()
		local listed = OpenBackpack.openBackpack(UDim2.new(1, -OPEN_RIGHT, 0, Theme.Edge), isOpen)
		chooseOn(listed)
		keepButtonOff(listed)
		return create("ScreenGui")({
			Name = NAME,
			ResetOnSpawn = false,
			DisplayOrder = OVER_WARNINGS,
			Enabled = isOnFoot,
			create("UIScale")({ Scale = Screen.scale }),
			BackpackButton.backpackButton({
				Position = UDim2.new(1, -BUTTON_RIGHT, 0, Theme.Edge),
				Keys = KEYS,
				IsOpen = isOpen,
				Press = turnOver,
			}),
			listed,
		} :: any)
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))
end

return Module
