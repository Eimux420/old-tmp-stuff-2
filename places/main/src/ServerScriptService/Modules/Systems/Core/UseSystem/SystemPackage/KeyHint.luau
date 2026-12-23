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

const SIZE, TAPE_SIZE = 22, 28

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
	A component. isShown can hide it. On tape it is drawn with the pen.
]]
function Module.keyHint(keys: Keys, isShown: (() -> boolean)?, isOnTape: boolean?): Instance
	local function keyNow(): Enum.KeyCode?
		if Screen.isTouch() then
			return nil
		end
		return if Screen.isGamepad() then keys.PadKey else keys.Key
	end
	const size = if isOnTape then TAPE_SIZE else SIZE
	return create("ImageLabel")({
		Name = "KeyHint",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = Theme.Words,
		BackgroundTransparency = function()
			return if isOnTape or Screen.isGamepad() then 1 else 0
		end,
		-- Roblox's pictures of the buttons are white.
		ImageColor3 = if isOnTape then Theme.Ink else nil,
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
		if isOnTape
			then create("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				Thickness = 2.5,
				Color = Theme.Ink,
				Enabled = function()
					return not Screen.isGamepad()
				end,
			} :: any)
			else nil,
		create("TextLabel")({
			Name = "Key",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = if isOnTape then Theme.Marker else Theme.Bold,
			TextSize = if isOnTape then 19 else 14,
			TextColor3 = if isOnTape then Theme.Ink else Theme.Panel,
			Text = function()
				local key = keyNow()
				return if key and not Screen.isGamepad() then nameOf(key) else ""
			end,
		}),
	} :: any)
end

return Module
