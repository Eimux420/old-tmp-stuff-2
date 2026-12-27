--!strict

const KeepClear = require("@game/ServerScriptService/Modules/Shared/Look/KeepClear")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")

--[[
	Where the one warning goes when something stands in its place that the player needs
	at that moment, such as the button whose press it answers.
]]
local Module = {}

export type Place = "OnFoot" | "InCar" | "AtWork"

-- What it keeps off, for ScreenThings, with what matters most first. The gauges are only
-- there to look at, so it lies on them for a few seconds before it lies on a button.
Module.KeptOff = {
	OnFoot = { "UseButton", "Jump", "Run", "Drop", "Stick", "Bag", "View", "Needs" },
	InCar = { "Handbrake", "Choke" },
	-- There it stands at the bottom, where nothing else is.
	AtWork = {},
} :: { [Place]: { ScreenThings.Name } }

-- Pixels around it. Its ends are torn, and it is a little turned.
const GAP = 6

export type Look = {
	Place: Place,
	-- The size of the strip, in pixels
	Size: Vector2,
	-- The size of what is free on the screen, below Roblox's bar and between the notches
	Screen: Vector2,
	-- The places of what it keeps off, in the order of KeptOff
	Taken: { Rect },
}

--[[
	The middle of a strip whose middle would be at this point if it were alone on the
	screen. When a small phone has no free place at all, it gives up what matters least
	first. In a car it only goes sideways, because it stands between the row of
	buttons and the pedals there.
]]
function Module.find(at: Vector2, look: Look): Vector2
	const size = look.Size + 2 * Vector2.one * GAP
	const half = size / 2
	const isLevel = look.Place == "InCar"
	const room = Rect.new(
		-GAP,
		if isLevel then at.Y - half.Y else -GAP,
		look.Screen.X + GAP,
		if isLevel then at.Y + half.Y else look.Screen.Y + GAP
	)
	for count = #look.Taken, 1, -1 do
		const taken = table.move(look.Taken, 1, count, 1, {})
		const place = KeepClear.find(at, size, taken, room)
		if KeepClear.isFree(Rect.new(place - half, place + half), taken) then
			return place
		end
	end
	return at
end

return Module
