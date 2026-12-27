--!strict

const ModelPicture = require("@game/ServerScriptService/Modules/Shared/Look/ModelPicture")
const Models = require("@game/ServerScriptService/Modules/Shared/Models")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SheetLoad = require("@game/ServerScriptService/Modules/Shared/Look/SheetLoad")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudState = require("./_HudState")
const PartConfig = require("../PartConfig")

const create, show = Vide.create, Vide.show

--[[
	The board on the barn's wall with the hand tools. The one that the player works
	with hangs there with its name, drawn from its finished model, so that it is the
	same as in the hand. Of the others there is only the painted shape where they will
	hang. It takes no taps.
]]
local Module = {}

-- By the id of the tool
const PICTURES: { [string]: Sheet.Name } = {
	wrench = "Wrench",
	socket_set = "SocketSet",
	ratchet = "Ratchet",
}

const LEAST_HEIGHT, MOST_HEIGHT = 150, 224
const BOARD = Sheet.sizeOf("Board")
const BLUE = Color3.fromRGB(78, 117, 144)
const PAINTED = Color3.fromRGB(28, 48, 62)
-- In parts of the board: its frame, and how wide a tool is
const FRAME, TOOL_WIDTH = 0.05, 0.8
const NAME_HEIGHT, NAME_SIZE = 24, 14
-- How a finished tool hangs there: its front to us, and its handle to the right
const FRONT, HANDLE_RIGHT = Vector3.new(0, 0, -1), Vector3.new(1, 0, 0)

--[[
	How big the board is where this much height is free, in units.
]]
function Module.sizeFor(free: number): Vector2
	local height = math.clamp(free, LEAST_HEIGHT, MOST_HEIGHT)
	return Vector2.new(math.round(height * BOARD.X / BOARD.Y), height)
end

local function nameTape(tool: PartConfig.Tool, isHeld: () -> boolean): Instance
	return create("Frame")({
		Name = "Name",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(0.94, 0, 0, NAME_HEIGHT),
		BackgroundTransparency = 1,
		Rotation = -1,
		Visible = isHeld,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
		}),
		create("TextLabel")({
			Name = "Words",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.Marker,
			TextSize = NAME_SIZE,
			TextColor3 = Theme.Ink,
			Text = tool.Name,
		}),
	} :: any)
end

local function place(tool: PartConfig.Tool, index: number, isShown: () -> boolean): Instance
	local function isHeld(): boolean
		return HudState.Tool() == tool.Id
	end
	-- Whether the model is there is asked each time that the board comes up.
	local function hasModel(): boolean
		return isShown() and isHeld() and Models:Has(tool.Id)
	end
	local function middle(): UDim2
		return UDim2.fromScale(0.5, if isHeld() then 0.28 else 0.5)
	end
	local name = PICTURES[tool.Id]
	local picture = Sheet.sizeOf(name)
	local shape = picture.X / picture.Y
	local share = (1 - 2 * FRAME) / #PartConfig.Tools
	return create("Frame")({
		Name = tool.Id,
		Position = UDim2.fromScale(0.5, FRAME + share * (index - 0.5)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(0.88, share * 0.84),
		BackgroundTransparency = 1,
		create("ImageLabel")({
			Name = "Tool",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = middle,
			Size = UDim2.fromScale(TOOL_WIDTH, 1),
			Visible = function()
				return not hasModel()
			end,
			ImageColor3 = function()
				return if isHeld() then Color3.new(1, 1, 1) else PAINTED
			end,
			ImageTransparency = function()
				return if isHeld() then 0 else 0.45
			end,
			BackgroundTransparency = 1,
			Sheet.show(name),
			create("UIAspectRatioConstraint")({
				AspectRatio = shape,
				DominantAxis = Enum.DominantAxis.Width,
			}),
		} :: any),
		show(hasModel, function()
			return create("Frame")({
				Name = "Model",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = middle,
				Size = UDim2.fromScale(TOOL_WIDTH, 1),
				BackgroundTransparency = 1,
				ModelPicture.picture(tool.Id, {
					From = FRONT,
					Up = HANDLE_RIGHT,
					Shape = shape,
				}),
				create("UIAspectRatioConstraint")({
					AspectRatio = shape,
					DominantAxis = Enum.DominantAxis.Width,
				}),
			} :: any)
		end),
		nameTape(tool, isHeld),
		PenRing.penRing(isHeld),
	} :: any)
end

--[[
	A component. free is the height that it may take, in units.
]]
function Module.toolBoard(order: number, free: () -> number, isShown: () -> boolean): Instance
	local places = {}
	for index, tool in PartConfig.Tools do
		table.insert(places, place(tool, index, isShown))
	end
	return create("Frame")({
		Name = "ToolBoard",
		LayoutOrder = order,
		Size = function()
			local size = Module.sizeFor(free())
			return UDim2.fromOffset(size.X, size.Y)
		end,
		BackgroundTransparency = 1,
		Visible = isShown,
		create("ImageLabel")({
			Name = "Board",
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			-- Plain blue until the picture is there
			BackgroundColor3 = BLUE,
			BackgroundTransparency = SheetLoad.plain,
			Sheet.show("Board"),
		} :: any),
		places,
	} :: any)
end

return Module
