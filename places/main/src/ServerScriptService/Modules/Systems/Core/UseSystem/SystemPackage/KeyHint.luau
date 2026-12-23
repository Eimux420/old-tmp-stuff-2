--!strict

const UserInputService = game:GetService("UserInputService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The picture of the key, or of the gamepad's button, that does the same as
	the button on the screen it stands in. On touch there is none.
]]
local Module = {}

-- What does it on each, or nil when no single key does.
export type Keys = {
	Key: Enum.KeyCode?,
	PadKey: Enum.KeyCode?,
}

const SIZE = 22

-- What a keyboard types with these keys can be a letter, as on a Lithuanian
-- one. The number is on the key all the same.
const NUMBERS: { [Enum.KeyCode]: string? } = {
	[Enum.KeyCode.One] = "1",
	[Enum.KeyCode.Two] = "2",
	[Enum.KeyCode.Three] = "3",
}

-- The key in the same place says something else on a French keyboard.
local function nameOf(key: Enum.KeyCode): string
	local name = NUMBERS[key] or UserInputService:GetStringForKeyCode(key)
	return if name ~= "" then name else key.Name
end

--[[
	A component. isShown can hide it.
]]
function Module.keyHint(keys: Keys, isShown: (() -> boolean)?): Instance
	local function keyNow(): Enum.KeyCode?
		if Screen.isTouch() then
			return nil
		end
		return if Screen.isGamepad() then keys.PadKey else keys.Key
	end
	return create("ImageLabel")({
		Name = "KeyHint",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(SIZE, SIZE),
		BackgroundColor3 = Theme.Words,
		BackgroundTransparency = function()
			return if Screen.isGamepad() then 1 else 0
		end,
		Image = function()
			local key = keyNow()
			return if key and Screen.isGamepad()
				then UserInputService:GetImageForKeyCode(key)
				else ""
		end,
		Visible = function()
			return keyNow() ~= nil and (isShown == nil or isShown())
		end,
		create("UICorner")({ CornerRadius = UDim.new(0, 5) }),
		create("TextLabel")({
			Name = "Key",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			TextSize = 14,
			TextColor3 = Theme.Panel,
			Text = function()
				local key = keyNow()
				return if key and not Screen.isGamepad() then nameOf(key) else ""
			end,
		}),
	} :: any)
end

return Module
