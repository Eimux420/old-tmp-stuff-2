--!strict

const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ButtonLook = require("./_ButtonLook")
const ButtonPlace = require("./_ButtonPlace")
const JumpButton = require("./_JumpButton")
const UseSharedService = require("../UseSharedService")
const Uses = require("./_Uses")

const create, source = Vide.create, Vide.source

--[[
	The one button. It sticks on the best use in reach and says what it does.
	Everything else in reach has a dot, without words. A place that says
	no has an X on it.
]]
local Module = {}

export type Mark = {
	Use: Uses.Use,
	-- The one that has the button. The others have a dot.
	IsBest: boolean,
	Tap: () -> (),
	-- A finger or the mouse went down on it.
	Down: (input: InputObject) -> (),
}

type Shown = {
	Mark: Vide.Source<Mark>,
	Button: TextButton,
	Cross: Frame?,
	-- Peeling, its tape falls off before it is gone.
	Destroy: (isPeeling: boolean) -> (),
}

const RENDER_STEP = "UseButton"
-- How far over the thing the button is, in studs.
const LIFT = Vector3.new(0, 1.5, 0)
-- Kept free at the bottom of the screen, for putting down. On a touch screen the
-- buttons for jumping and running are there too.
const BOTTOM = 96
-- The button "View" stands in the top right corner, as high as ours, and the
-- backpack's beside it.
const CORNER_WIDTH = 2 * 92 + Theme.Gap
const BACKPACK_HEIGHT = 60
-- What somebody reads at the left, from the edge on. The button never lies on it.
const TO_READ: { ScreenThings.Name } = { "Needs", "Card" }

-- What an open list takes of that corner, before the screen's scale
local listSize = Vector2.zero
const shown: { [string]: Shown? } = {}
local gui: ScreenGui? = nil

-- How full the button is, from 0 to 1.
const filled = source(0)
-- Whether it says how long it has to be held.
const isHinting = source(false)

local function newShown(mark: Mark): Shown
	local current = source(mark)
	local destroy, button = Vide.root(function(): TextButton
		return ButtonLook.newButton({
			Use = function()
				return current().Use
			end,
			IsBest = function()
				return current().IsBest
			end,
			Filled = filled,
			IsHinting = isHinting,
			Tap = function()
				current().Tap()
			end,
			Down = function(input)
				current().Down(input)
			end,
			Parent = gui,
		})
	end)
	return {
		Mark = current,
		Button = button,
		Cross = nil,
		Destroy = function(isPeeling)
			destroy()
			if isPeeling then
				ButtonLook.peelOff(button)
			else
				button:Destroy()
			end
		end,
	}
end

local function setCross(current: Shown, mark: Mark)
	local isRefused = mark.Use.Look == "Refused"
	if isRefused and current.Cross == nil then
		current.Cross = ButtonLook.newCross(gui)
	elseif not isRefused and current.Cross then
		current.Cross:Destroy()
		current.Cross = nil
	end
end

-- What is not free for the button in the top right corner, with a gap around it.
local function cornerSize(): Vector2
	local around = Theme.Edge + Theme.Gap
	local buttons =
		Vector2.new(CORNER_WIDTH + around, math.max(ButtonLook.height(), BACKPACK_HEIGHT) + around)
	return buttons:Max(listSize)
end

local function roomBelow(): number
	return if Screen.isTouch()
		then JumpButton.find().Up + JumpButton.Gap
		else BOTTOM * Screen.scale()
end

-- The button stays on the screen, because its key works also while the player
-- looks past the thing.
local function placeButton(button: TextButton, point: Vector3, screen: ScreenGui)
	local scale = Screen.scale()
	local at = ButtonPlace.find(Vector2.new(point.X, point.Y), button.AbsoluteSize, {
		View = Screen.view(),
		Edge = Theme.Edge * scale,
		Top = Screen.topBar(),
		Bottom = roomBelow(),
		Corner = cornerSize() * scale,
		Thumbs = if Screen.isTouch() then JumpButton.corner() else Vector2.zero,
		Cards = ScreenThings.find(TO_READ, screen),
		Goal = ScreenThings.find({ "Goal" }, screen)[1],
	})
	button.Position = UDim2.fromOffset(at.X, at.Y)
end

-- A dot would take the taps that are meant for jumping and running.
local function isOnThumb(button: TextButton, point: Vector3): boolean
	local at = Vector2.new(point.X, point.Y)
	return Screen.isTouch()
		and ButtonPlace.isInCorner(at, button.AbsoluteSize, Screen.view(), JumpButton.corner())
end

-- Follows the things, once the camera has moved.
local function place()
	local camera, screen = workspace.CurrentCamera, gui
	if screen == nil then
		return
	end
	for _, current in shown do
		if current == nil then
			continue
		end
		local mark, button, cross = current.Mark(), current.Button, current.Cross
		-- What it was on is gone, and the next look takes the button away, a tenth of a
		-- second later at most. Until then it stays, or it would fly across the screen.
		if not UseSharedService.isInWorld(mark.Use.Place) then
			continue
		end
		local at = UseSharedService.positionOf(mark.Use.Place)
		local middle, isOnScreen = camera:WorldToViewportPoint(at)
		if cross then
			cross.Visible = isOnScreen
			cross.Position = UDim2.fromOffset(middle.X, middle.Y)
		end
		-- A button stays under the finger that is on it. Pressed, it is a few pixels
		-- narrower, and a place for that can be far away. Then the tap would miss it.
		if button.GuiState == Enum.GuiState.Press then
			continue
		end
		if mark.IsBest then
			button.Visible = middle.Z > 0
			local over = camera:WorldToViewportPoint(at + LIFT)
			-- The point over it can be behind the camera of a player who looks
			-- straight down at it.
			placeButton(button, if over.Z > 0 then over else middle, screen)
		else
			button.Visible = isOnScreen and not isOnThumb(button, middle)
			button.Position = UDim2.fromOffset(middle.X, middle.Y)
		end
	end
end

--[[
	Makes room for the button, once, in this PlayerGui.
]]
function Module:SetUp(playerGui: Instance)
	gui = create("ScreenGui")({
		Name = "UseButton",
		DisplayOrder = 3,
		ResetOnSpawn = false,
		-- The space WorldToViewportPoint answers in.
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		Parent = playerGui,
	}) :: ScreenGui
end

--[[
	Keeps the button off this much of the top right corner, for a list that is
	open there. Zero leaves only the buttons that always stand in it.
]]
function Module:KeepOff(size: Vector2)
	listSize = size
end

--[[
	Keeps the button off this card at the left while the card is visible.
]]
function Module:KeepOffCard(newCard: GuiObject)
	ScreenThings.add("Card", newCard)
end

--[[
	Says how full the button is that the player holds, from 0 to 1, and whether it
	tells how long that takes.
]]
function Module:SetHold(newFilled: number, newIsHinting: boolean)
	filled(newFilled)
	isHinting(newIsHinting)
end

--[[
	Shows exactly these.
]]
function Module:Show(marks: { Mark })
	if gui == nil then
		return
	end
	local wasEmpty = next(shown) == nil
	local wanted: { [string]: boolean? } = {}
	-- With another button there already, one that falls would only be in the way.
	local hasBest = false
	for _, mark in marks do
		-- A finger that has held a button to the end is still on it. When the same
		-- thing takes only a tap after that, letting go would be one.
		local key = if mark.Use.Hold then `{mark.Use.Key} held` else mark.Use.Key
		wanted[key] = true
		hasBest = hasBest or mark.IsBest
		local current = shown[key]
		if current == nil then
			current = newShown(mark)
			shown[key] = current
		else
			current.Mark(mark)
		end
		if mark.IsBest then
			ScreenThings.add("UseButton", (current :: Shown).Button)
		end
		setCross(current :: Shown, mark)
	end
	for key, current in shown do
		if current and not wanted[key] then
			if current.Cross then
				current.Cross:Destroy()
			end
			current.Destroy(current.Mark().IsBest and not hasBest)
			shown[key] = nil
		end
	end
	local isEmpty = next(shown) == nil
	if wasEmpty and not isEmpty then
		-- Not one of the scheduler's loops: the button has to follow the camera
		-- within the same frame.
		RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, place)
	elseif isEmpty and not wasEmpty then
		RunService:UnbindFromRenderStep(RENDER_STEP)
	end
end

return Module
