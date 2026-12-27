--!strict

const Sheet = require("./Sheet")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	The small signs beside our words, drawn with the pen. A sign that is another one
	turned or mirrored has no picture of its own.
]]
local Module = {}

type Drawn = { Picture: Sheet.Name, Turn: number?, IsTurnedOver: boolean? }

Module.Icons = {
	Back = { Picture = "IconBack" },
	Bag = { Picture = "IconBag" },
	Battery = { Picture = "IconBattery" },
	Bowl = { Picture = "IconBowl" },
	Choke = { Picture = "IconChoke" },
	Cross = { Picture = "IconCross" },
	Down = { Picture = "IconArrow", Turn = -90 },
	Fuel = { Picture = "IconFuel" },
	GetOut = { Picture = "IconGetOut" },
	Hand = { Picture = "IconHand" },
	Handbrake = { Picture = "IconHandbrake" },
	Jump = { Picture = "IconJump" },
	Left = { Picture = "BigArrow" },
	Lights = { Picture = "IconLight" },
	Lock = { Picture = "IconLock" },
	Loosen = { Picture = "BigTurn", IsTurnedOver = true },
	Note = { Picture = "IconNote" },
	Right = { Picture = "BigArrow", IsTurnedOver = true },
	Run = { Picture = "IconRun" },
	Snow = { Picture = "IconSnow" },
	Stop = { Picture = "IconStop" },
	Tick = { Picture = "IconTick" },
	Tighten = { Picture = "BigTurn" },
	Undo = { Picture = "IconUndo" },
	Up = { Picture = "IconArrow", Turn = 90 },
	View = { Picture = "IconView" },
	Warm = { Picture = "IconWarm" },
} :: { [string]: Drawn }

export type Name =
	"Back"
	| "Bag"
	| "Battery"
	| "Bowl"
	| "Choke"
	| "Cross"
	| "Down"
	| "Fuel"
	| "GetOut"
	| "Hand"
	| "Handbrake"
	| "Jump"
	| "Left"
	| "Lights"
	| "Lock"
	| "Loosen"
	| "Note"
	| "Right"
	| "Run"
	| "Snow"
	| "Stop"
	| "Tick"
	| "Tighten"
	| "Undo"
	| "Up"
	| "View"
	| "Warm"

export type Spec = {
	Icon: () -> Name,
	Colour: () -> Color3,
	-- Its side
	Size: number | () -> number,
	LayoutOrder: number?,
	IsShown: (() -> boolean)?,
}

--[[
	A component.
]]
function Module.icon(spec: Spec): Instance
	local function drawn(): Drawn
		return Module.Icons[spec.Icon()]
	end
	local function property(name: string): () -> unknown
		return function()
			return Sheet.show(drawn().Picture, drawn().IsTurnedOver)[name]
		end
	end
	return create("Frame")({
		Name = "Icon",
		LayoutOrder = spec.LayoutOrder or 0,
		Size = function()
			local size = if type(spec.Size) == "number" then spec.Size else spec.Size()
			return UDim2.fromOffset(size, size)
		end,
		BackgroundTransparency = 1,
		Visible = spec.IsShown or true,
		-- Roblox doesn't draw it turned right inside a UIListLayout.
		create("ImageLabel")({
			Name = "Sign",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = Sheet.Image,
			ImageColor3 = spec.Colour,
			ImageRectOffset = property("ImageRectOffset"),
			ImageRectSize = property("ImageRectSize"),
			Rotation = function()
				return drawn().Turn or 0
			end,
		} :: any),
	} :: any)
end

return Module
