--!strict

const Players = game:GetService("Players")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const PartConfig = require("../PartConfig")

const create, source = Vide.create, Vide.source

--[[
	The fixed buttons and words of carrying and Work mode. The rest of the
	client writes the sources below, and the screen follows them.
]]

export type Mode = "OnFoot" | "Carrying" | "Working"

export type Actions = {
	Back: () -> (),
	Drop: () -> (),
	Undo: () -> (),
	LiftOff: () -> (),
	PickTool: (toolId: string) -> (),
}

const PANEL = Color3.fromRGB(22, 26, 34)
const RAISED = Color3.fromRGB(48, 55, 70)
const WORDS = Color3.fromRGB(245, 247, 250)
const QUIET = Color3.fromRGB(176, 184, 198)
const YELLOW = Color3.fromRGB(255, 205, 64)
const GREEN = Color3.fromRGB(94, 214, 112)
const BLUE = Color3.fromRGB(86, 156, 255)
const RED = Color3.fromRGB(240, 96, 84)

-- Room for a finger on every button.
const HEIGHT = 52
const EDGE = 12
const BOLD, PLAIN = Enum.Font.GothamBold, Enum.Font.GothamMedium

local Module = {}

Module.Mode = source("OnFoot" :: Mode)
-- Whether to show buttons for fingers instead of keys to press.
Module.IsTouch = source(false)
Module.IsGamepad = source(false)
-- What is carried, or what is worked on.
Module.Title = source("")
Module.State = source("")
Module.Score = source(0)
Module.Tool = source(PartConfig.FirstTool)
Module.IsLoosening = source(false)
-- Whole seconds left to take a fit back.
Module.UndoLeft = source(0)
Module.CanLiftOff = source(false)
Module.Message = source("")

local function corner(radius: number): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0, radius) })
end

local function keyHint(pc: string, gamepad: string): string
	if Module.IsTouch() then
		return ""
	end
	return if Module.IsGamepad() then `[{gamepad}] ` else `[{pc}] `
end

type ButtonSpec = {
	Name: string,
	Text: () -> string,
	Width: number,
	Color: () -> Color3,
	IsShown: (() -> boolean)?,
	Order: number?,
	Tap: () -> (),
}

local function button(spec: ButtonSpec): Instance
	return create("TextButton")({
		Name = spec.Name,
		Size = UDim2.fromOffset(spec.Width, HEIGHT),
		BackgroundColor3 = spec.Color,
		BackgroundTransparency = 0.1,
		Font = BOLD,
		TextSize = 17,
		TextColor3 = WORDS,
		Text = spec.Text,
		Visible = spec.IsShown or true,
		LayoutOrder = spec.Order or 0,
		Activated = function()
			spec.Tap()
		end,
		corner(14),
	} :: any)
end

-- A row or column of buttons that hugs a corner of the screen.
local function stack(
	name: string,
	anchor: Vector2,
	position: UDim2,
	direction: Enum.FillDirection,
	children: { Instance }
): Instance
	return create("Frame")({
		Name = name,
		AnchorPoint = anchor,
		Position = position,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({
			FillDirection = direction,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
		children,
	} :: any)
end

local function isWorking(): boolean
	return Module.Mode() == "Working"
end

-- The name of the part, its bolt score, and a bar of it.
local function titlePanel(): Instance
	local function color(): Color3
		local score = Module.Score()
		return if score >= 1 then GREEN elseif score > 0 then YELLOW else QUIET
	end
	return create("Frame")({
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(290, HEIGHT),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		Visible = isWorking,
		corner(14),
		create("TextLabel")({
			Name = "Part",
			Position = UDim2.fromOffset(14, 7),
			Size = UDim2.new(1, -28, 0, 20),
			BackgroundTransparency = 1,
			Font = BOLD,
			TextSize = 16,
			TextColor3 = WORDS,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = Module.Title,
		}),
		create("TextLabel")({
			Name = "State",
			Position = UDim2.fromOffset(14, 7),
			Size = UDim2.new(1, -28, 0, 20),
			BackgroundTransparency = 1,
			Font = BOLD,
			TextSize = 16,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = function()
				return `{Module.State()} {math.round(Module.Score() * 100)}%`
			end,
		}),
		create("Frame")({
			Name = "Bar",
			Position = UDim2.new(0, 14, 1, -18),
			Size = UDim2.new(1, -28, 0, 8),
			BackgroundColor3 = RAISED,
			corner(4),
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(Module.Score(), 1)
				end,
				BackgroundColor3 = color,
				corner(4),
			}),
		}),
	} :: any)
end

-- The test's switch between the three tools.
local function toolSwitch(actions: Actions): Instance
	local buttons: { Instance } = {}
	for order, tool in PartConfig.Tools do
		table.insert(
			buttons,
			button({
				Name = tool.Id,
				Width = 96,
				Order = order,
				Text = function()
					return `{tool.Name}\n{tool.BoltSeconds} s`
				end,
				Color = function()
					return if Module.Tool() == tool.Id then BLUE else PANEL
				end,
				IsShown = isWorking,
				Tap = function()
					actions.PickTool(tool.Id)
				end,
			})
		)
	end
	return stack(
		"Tools",
		Vector2.new(0.5, 1),
		UDim2.new(0.5, 0, 1, -EDGE),
		Enum.FillDirection.Horizontal,
		buttons
	)
end

-- Fingers have one kind of press, so a switch says which way it turns.
local function wayButton(name: string, isLoosening: boolean, order: number): Instance
	return button({
		Name = name,
		Width = 104,
		Order = order,
		Text = function()
			return name
		end,
		Color = function()
			return if Module.IsLoosening() == isLoosening then BLUE else PANEL
		end,
		IsShown = function()
			return isWorking() and Module.IsTouch()
		end,
		Tap = function()
			Module.IsLoosening(isLoosening)
		end,
	})
end

local function helpLine(): Instance
	return create("TextLabel")({
		Name = "Help",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -EDGE - HEIGHT - 8),
		Size = UDim2.fromOffset(760, 20),
		BackgroundTransparency = 1,
		Font = PLAIN,
		TextSize = 15,
		TextColor3 = WORDS,
		TextStrokeTransparency = 0.6,
		Visible = isWorking,
		Text = function()
			if Module.IsTouch() then
				return "Hold a ring to turn it. Drag to look around."
			elseif Module.IsGamepad() then
				return "Left stick: choose a ring. RT: tighten. LT: loosen. Right stick: look around."
			end
			return "Hold left mouse on a ring: tighten. Right mouse: loosen. "
				.. "Scroll: one step. A D W S: look around."
		end,
	} :: any)
end

local function message(): Instance
	return create("TextLabel")({
		Name = "Message",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8 + HEIGHT + 10),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 40),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		Font = BOLD,
		TextSize = 18,
		TextColor3 = WORDS,
		Visible = function()
			return Module.Message() ~= ""
		end,
		Text = Module.Message,
		corner(12),
		create("UIPadding")({ PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }),
	} :: any)
end

--[[
	Puts the screen up, once.
]]
function Module.mount(actions: Actions)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "PartHud",
			ResetOnSpawn = false,
			DisplayOrder = 5,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			titlePanel(),
			toolSwitch(actions),
			helpLine(),
			message(),
			stack(
				"Leave",
				Vector2.new(0, 0),
				UDim2.fromOffset(EDGE, 8),
				Enum.FillDirection.Vertical,
				{
					button({
						Name = "Back",
						Width = 112,
						Text = function()
							return `{keyHint("Q", "B")}Back`
						end,
						Color = function()
							return RAISED
						end,
						IsShown = isWorking,
						Tap = actions.Back,
					}),
				}
			),
			stack(
				"Way",
				Vector2.new(0, 1),
				UDim2.new(0, EDGE, 1, -EDGE),
				Enum.FillDirection.Horizontal,
				{ wayButton("Tighten", false, 1), wayButton("Loosen", true, 2) }
			),
			stack(
				"Part",
				Vector2.new(1, 1),
				UDim2.new(1, -EDGE, 1, -EDGE),
				Enum.FillDirection.Vertical,
				{
					button({
						Name = "Undo",
						Width = 132,
						Order = 1,
						Text = function()
							return `{keyHint("Z", "Y")}Undo ({Module.UndoLeft()})`
						end,
						Color = function()
							return RED
						end,
						IsShown = function()
							return isWorking() and Module.UndoLeft() > 0
						end,
						Tap = actions.Undo,
					}),
					button({
						Name = "LiftOff",
						Width = 132,
						Order = 2,
						Text = function()
							return `{keyHint("E", "X")}Lift off`
						end,
						Color = function()
							return BLUE
						end,
						IsShown = function()
							return isWorking() and Module.CanLiftOff()
						end,
						Tap = actions.LiftOff,
					}),
				}
			),
			stack(
				"Carry",
				Vector2.new(0.5, 1),
				UDim2.new(0.5, 0, 1, -EDGE),
				Enum.FillDirection.Horizontal,
				{
					button({
						Name = "Drop",
						Width = 190,
						Text = function()
							return `{keyHint("Q", "B")}Drop {string.lower(Module.Title())}`
						end,
						Color = function()
							return RAISED
						end,
						IsShown = function()
							return Module.Mode() == "Carrying"
						end,
						Tap = actions.Drop,
					}),
				}
			),
		} :: any)
	end, Players.LocalPlayer:WaitForChild("PlayerGui"))
end

return Module
