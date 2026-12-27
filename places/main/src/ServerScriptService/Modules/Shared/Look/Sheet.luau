--!strict

--[[
	The one picture that holds every small picture of our screens, and where each
	of them lies in it. We drew them all (docs/specs/ui-look.md). A changed picture
	is a new upload, and the developer says yes to each of those.
]]
local Module = {}

Module.Image = "rbxassetid://83031557865268"
-- Its side, in pixels
Module.Size = 1024
-- It is drawn at twice the size it has on the screen, so it stays sharp.
Module.PixelsPerUnit = 2

export type Picture = {
	X: number,
	Y: number,
	Width: number,
	Height: number,
	-- The free edge around the thing, in units, where its shadow lies
	Edge: number,
	-- The picture that this one is a piece of
	PieceOf: string?,
}

Module.Pictures = {
	Bag = { X = 470, Y = 0, Width = 326, Height = 212, Edge = 4 },
	BigArrow = { X = 922, Y = 300, Width = 96, Height = 96, Edge = 1 },
	BigTurn = { X = 922, Y = 398, Width = 96, Height = 96, Edge = 1 },
	Board = { X = 798, Y = 0, Width = 170, Height = 298, Edge = 3 },
	Bread1 = { X = 126, Y = 810, Width = 124, Height = 124, Edge = 4 },
	Bread2 = { X = 868, Y = 806, Width = 124, Height = 124, Edge = 4 },
	Bread3 = { X = 0, Y = 788, Width = 124, Height = 124, Edge = 4 },
	Bread4 = { X = 420, Y = 774, Width = 124, Height = 124, Edge = 4 },
	ChokeKnob = { X = 868, Y = 648, Width = 156, Height = 156, Edge = 4 },
	Display = { X = 610, Y = 538, Width = 272, Height = 108, Edge = 4 },
	Envelope = { X = 226, Y = 456, Width = 272, Height = 140, Edge = 4 },
	IconArrow = { X = 922, Y = 932, Width = 60, Height = 60, Edge = 1 },
	IconBack = { X = 186, Y = 936, Width = 60, Height = 60, Edge = 1 },
	IconBag = { X = 162, Y = 626, Width = 60, Height = 60, Edge = 1 },
	IconBattery = { X = 0, Y = 914, Width = 60, Height = 60, Edge = 1 },
	IconBowl = { X = 610, Y = 456, Width = 60, Height = 60, Edge = 1 },
	IconChoke = { X = 798, Y = 906, Width = 60, Height = 60, Edge = 1 },
	IconCross = { X = 372, Y = 962, Width = 60, Height = 60, Edge = 1 },
	IconFuel = { X = 62, Y = 914, Width = 60, Height = 60, Edge = 1 },
	IconGetOut = { X = 378, Y = 900, Width = 60, Height = 60, Edge = 1 },
	IconHand = { X = 922, Y = 496, Width = 60, Height = 60, Edge = 1 },
	IconHandbrake = { X = 440, Y = 900, Width = 60, Height = 60, Edge = 1 },
	IconJump = { X = 946, Y = 558, Width = 60, Height = 60, Edge = 1 },
	IconLight = { X = 546, Y = 774, Width = 60, Height = 60, Edge = 1 },
	IconLock = { X = 248, Y = 936, Width = 60, Height = 60, Edge = 1 },
	IconNote = { X = 434, Y = 962, Width = 60, Height = 60, Edge = 1 },
	IconRun = { X = 884, Y = 558, Width = 60, Height = 60, Edge = 1 },
	IconSnow = { X = 712, Y = 214, Width = 60, Height = 60, Edge = 1 },
	IconStop = { X = 798, Y = 844, Width = 60, Height = 60, Edge = 1 },
	IconTick = { X = 310, Y = 936, Width = 60, Height = 60, Edge = 1 },
	IconTurn = { X = 860, Y = 932, Width = 60, Height = 60, Edge = 1 },
	IconUndo = { X = 124, Y = 936, Width = 60, Height = 60, Edge = 1 },
	IconView = { X = 420, Y = 712, Width = 60, Height = 60, Edge = 1 },
	-- The steam over the bowl
	IconWarm = { X = 627, Y = 456, Width = 28, Height = 27, Edge = 0, PieceOf = "IconBowl" },
	Page = { X = 0, Y = 0, Width = 468, Height = 308, Edge = 4 },
	PageSmall = { X = 0, Y = 310, Width = 416, Height = 128, Edge = 4 },
	PaintMark = { X = 252, Y = 810, Width = 124, Height = 124, Edge = 2 },
	PenRing = { X = 0, Y = 440, Width = 224, Height = 184, Edge = 4 },
	Ratchet = { X = 610, Y = 746, Width = 256, Height = 96, Edge = 4 },
	RingDashed = { X = 546, Y = 844, Width = 124, Height = 124, Edge = 2 },
	RingFull = { X = 672, Y = 844, Width = 124, Height = 124, Edge = 2 },
	Roll = { X = 0, Y = 626, Width = 160, Height = 160, Edge = 4 },
	SocketSet = { X = 162, Y = 712, Width = 256, Height = 96, Edge = 4 },
	StickRing = { X = 470, Y = 214, Width = 240, Height = 240, Edge = 2 },
	TapePad = { X = 712, Y = 300, Width = 208, Height = 236, Edge = 4 },
	TapeStrip = { X = 226, Y = 598, Width = 256, Height = 112, Edge = 4 },
	Thermometer = { X = 500, Y = 456, Width = 108, Height = 316, Edge = 4 },
	Wrench = { X = 610, Y = 648, Width = 256, Height = 96, Edge = 4 },
} :: { [string]: Picture }

-- One of the names above
export type Name = string

--[[
	The size of the thing itself in units, without the edge for its shadow.
]]
function Module.sizeOf(name: Name): Vector2
	local picture = Module.Pictures[name]
	local edge = 2 * picture.Edge
	return Vector2.new(picture.Width, picture.Height) / Module.PixelsPerUnit
		- Vector2.new(edge, edge)
end

--[[
	The properties that show this picture in an ImageLabel or an ImageButton.
	Turned over, it is its own mirror picture. The background is up to the caller.
]]
function Module.show(name: Name, isTurnedOver: boolean?): { [string]: unknown }
	local picture = Module.Pictures[name]
	local x, width = picture.X, picture.Width
	if isTurnedOver then
		x, width = x + width, -width
	end
	return {
		Image = Module.Image,
		ImageRectOffset = Vector2.new(x, picture.Y),
		ImageRectSize = Vector2.new(width, picture.Height),
	}
end

return Module
