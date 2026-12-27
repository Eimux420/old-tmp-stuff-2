--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const ScreenFacts = require("../ScreenFacts")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

const KEYS = { "W gas    S brake", "A D steer    Space handbrake" }
const XBOX_KEYS = { "RT gas    Left stick steer", "LT brake    B handbrake" }
const PLAYSTATION_KEYS = { "R2 gas    Left stick steer", "L2 brake    Circle handbrake" }
const TEXT_SIZE, LINE = 18, 20

export type Props = {
	-- Whether the driver shifts by hand
	HasGearKeys: () -> boolean,
	-- Whether the setup for testing is there, which a gamepad opens with a key
	HasSetup: () -> boolean,
}

local function getKeys(props: Props): { string }
	local isPlayStation, isGamepad = ScreenFacts.isPlayStation(), ScreenFacts.isGamepad()
	local keys = table.clone(
		if isPlayStation then PLAYSTATION_KEYS elseif isGamepad then XBOX_KEYS else KEYS
	)
	if props.HasGearKeys() then
		table.insert(
			keys,
			if isPlayStation then "R1 L1 gears" elseif isGamepad then "RB LB gears" else "E Q gears"
		)
	end
	if props.HasSetup() and isGamepad then
		table.insert(keys, if isPlayStation then "Create button setup" else "View button setup")
	end
	return keys
end

-- What the keys do, in short lines or in half as many long ones.
local function getLines(props: Props): { string }
	local keys = getKeys(props)
	if not ScreenFacts.isRoomy() then
		return keys
	end
	local lines = {}
	for i = 1, #keys, 2 do
		table.insert(lines, if keys[i + 1] then `{keys[i]}    {keys[i + 1]}` else keys[i])
	end
	return lines
end

--[[
	The keys of driving that no button on the screen shows, on a piece of tape at
	the bottom right. Every other key stands on its own button.
]]
local function keyList(props: Props): Frame
	return create("Frame")({
		Name = "KeyList",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -12),
		Size = function()
			local width = if ScreenFacts.isRoomy() then 400 else 216
			return UDim2.fromOffset(width, #getLines(props) * LINE + 16)
		end,
		BackgroundTransparency = 1,

		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
			IsSquare = true,
		}),
		create("TextLabel")({
			Name = "Words",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.Hand,
			Text = function()
				return table.concat(getLines(props), "\n")
			end,
			TextColor3 = Theme.Ink,
			TextSize = TEXT_SIZE,
		}),
	} :: any)
end

return keyList
