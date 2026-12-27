--!strict

const GuiService = game:GetService("GuiService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const StarterGui = game:GetService("StarterGui")
const StarterPlayer = game:GetService("StarterPlayer")
const UserInputService = game:GetService("UserInputService")

const PlayerControls = require("@game/ServerScriptService/Modules/Utilities/PlayerControls")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Button = require("@self/_Button")
const FullHands = require("@self/_FullHands")
const Keys = require("@self/_Keys")
const LongPress = require("./LongPress")
const Pace = require("@self/_Pace")
const RobloxThumbs = require("@self/_RobloxThumbs")
const RunButton = require("@self/_RunButton")
const StateRules = require("./StateRules")
const UseRules = require("./UseRules")
const UseSharedService = require("./UseSharedService")
const Uses = require("@self/_Uses")

-- Strict mode runs each binding twice, which shows the impure ones.
Vide.strict = RunService:IsStudio()

--[[
	The player's side of uses: one list of what they can do right here, and one
	button for the best of it. It also knows what the player is doing. So it
	says which keys work, takes Roblox's camera and controls away meanwhile, and
	sets how fast they walk.
]]
local Module = {}

-- Times a second the device looks at what is in reach.
const LOOK_HZ = 10
-- Seconds between two presses, so a double tap is one.
const PRESS_GAP = 0.3
-- Seconds that a tap or a click on the button counts as held.
const TAP_HOLD = 0.1
-- Seconds that the button stays on a dot the player tapped, and how many studs
-- that counts for it.
const TAP_TIME = 3
const TAP_WEIGHT = -1000
-- Times a second a button that is held fills up.
const HOLD_HZ = 60
-- Counts for a button that is held, more than a tap does. So nothing moves it
-- away from under the finger.
const HOLD_WEIGHT = -2000
-- Seconds that the button says how long to hold it, after a press that was too
-- short.
const HINT_TIME = 2

export type Use = Uses.Use

const localPlayer = Players.LocalPlayer

-- What each system lets the player use right now, by the system's name.
const offered: { [string]: { Use }? } = {}
-- What each system says the player is doing.
const said: { [string]: StateRules.State? } = {}
local state: StateRules.State = "Down"
local standsStill = false
-- What the button is on, and what is being pressed.
local best: Use? = nil
local pressed: Use? = nil
local lastPress = 0
local tapped: { Key: string, Until: number }? = nil
const longPress = LongPress.new()
const fullHands = FullHands.new()
-- Knows the name of the thing in the player's hands, such as "battery".
local readHands: (() -> string?)? = nil
-- What holds the button down on the screen, or nil for a key.
local finger: InputObject? = nil
local hintUntil = 0

-- Heard on this device each time the player starts to do something else.
Module.StateChanged = Signal.new() :: Signal.Signal<StateRules.State>

-- Heard on this device each time the player presses the button on something. One that
-- has to stay down counts once it is full.
Module.Pressed = Signal.new() :: Signal.Signal<Use>

local function humanoidOfPlayer(): Humanoid?
	local character = localPlayer.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- Uses Roblox's switch for walking. A place with the player scripts from before
-- 2026, such as a new Baseplate in Studio, has it somewhere else.
local function setStandsStill(isOn: boolean)
	if isOn == standsStill then
		return
	end
	standsStill = isOn
	local playerModule = StarterPlayer:FindFirstChild("PlayerModule")
	if playerModule and playerModule:IsA("ModuleScript") then
		(require(playerModule) :: any).ControlModule.Enabled = not isOn
		return
	end
	local scripts = localPlayer:FindFirstChild("PlayerScripts")
	local older = scripts and scripts:FindFirstChild("PlayerModule")
	if older and older:IsA("ModuleScript") then
		(require(older) :: any):GetControls():Enable(not isOn)
	end
end

local function isSaid(one: StateRules.State): boolean
	for _, each in said do
		if each == one then
			return true
		end
	end
	return false
end

-- A state keeps what it takes also while a stronger one counts. So the close
-- camera of Work mode stays when the player reads something there.
local function borrow()
	local isStill = false
	for one: StateRules.State, rule in StateRules.Rules do
		local borrower = `State {one}`
		if isSaid(one) then
			PlayerControls:Borrow(borrower, rule.Borrows)
			isStill = isStill or rule.StandsStill
		else
			PlayerControls:GiveBack(borrower)
		end
	end
	setStandsStill(isStill)
end

local function readState(): StateRules.State
	local humanoid = humanoidOfPlayer()
	if humanoid == nil or humanoid.Health <= 0 then
		return "Down"
	end
	local strongest: StateRules.State = StateRules.strongest(said)
	return if humanoid.Sit then StateRules.stronger(strongest, "Sitting") else strongest
end

local function updateState()
	local new: StateRules.State = readState()
	if new ~= state then
		state = new
		Keys:SetState(new)
		Module.StateChanged:Fire(new)
	end
end

-- What is behind the camera shows no button, so no key may use it either.
local function isAhead(place: BasePart | Attachment): boolean
	local view = workspace.CurrentCamera.CFrame
	return (UseSharedService.positionOf(place) - view.Position):Dot(view.LookVector) > 0
end

-- What the player can do here, and what only their full hands keep them from.
local function collect(from: Vector3): ({ Use }, { Use })
	local free: { Use }, needsHands: { Use } = {}, {}
	local function add(uses: { Use })
		for _, use in uses do
			if isAhead(use.Place) then
				local isFree = StateRules.allows(state, use.WithFullHands == true)
				table.insert(if isFree then free else needsHands, use)
			end
		end
	end
	for _, uses in offered do
		if uses then
			add(uses)
		end
	end
	add(Uses.ofServer(from))
	add(Uses.ofPrompts())
	return free, needsHands
end

local function choose(uses: { Use }, from: Vector3): Use?
	local choices: { UseRules.Choice } = {}
	local byKey: { [string]: Use } = {}
	for _, use in uses do
		local weight = use.Weight or 0
		if longPress:IsOn(use.Key) then
			weight += HOLD_WEIGHT
		elseif tapped and tapped.Key == use.Key and os.clock() < tapped.Until then
			weight += TAP_WEIGHT
		end
		byKey[use.Key] = use
		table.insert(choices, {
			Key = use.Key,
			At = UseSharedService.positionOf(use.Place),
			Weight = weight,
			Group = Uses.carOf(use.Place),
		})
	end
	local present = if best then best.Key else nil
	local key = UseRules.choose(choices, from, workspace.CurrentCamera.CFrame, present)
	return if key then byKey[key] else nil
end

-- What the button says where nothing works with full hands, or nil.
local function refuse(needsHands: { Use }, body: CFrame): Use?
	local view = workspace.CurrentCamera.CFrame
	local use = choose(fullHands:CameTo(needsHands, body, view, os.clock()), body.Position)
	return if use then FullHands.refusal(use, if readHands then readHands() else nil) else nil
end

local function act(use: Use)
	lastPress = os.clock()
	pressed = use
	Module.Pressed:Fire(use)
	use.Press()
end

local function press()
	local use = best
	if use == nil then
		return
	elseif use.Hold then
		hintUntil = 0
		longPress:Begin(use.Key, use.Hold)
	elseif os.clock() - lastPress >= PRESS_GAP then
		act(use)
	end
end

local function letGo()
	finger = nil
	if longPress:LetGo() then
		hintUntil = os.clock() + HINT_TIME
	end
	local use = pressed
	pressed = nil
	if use and use.LetGo then
		use.LetGo()
	end
end

-- Each finger has an input of its own for as long as it is down, and the mouse
-- has one for each of its buttons.
local function isSamePress(one: InputObject, other: InputObject): boolean
	return one == other
		or (
			one.UserInputType ~= Enum.UserInputType.Touch
			and one.UserInputType == other.UserInputType
		)
end

-- Finds the best use again, and shows it.
local function refresh()
	local humanoid = humanoidOfPlayer()
	local body = if humanoid then humanoid.RootPart else nil
	if body == nil or StateRules.Rules[state].Uses == "None" then
		best = nil
		Button:Show({})
		return
	end
	local speed = body.AssemblyLinearVelocity.Magnitude
	fullHands:Follow(state == "Carrying", body.Position, speed, os.clock())
	local uses, needsHands = collect(body.Position)
	best = choose(uses, body.Position)
	if best == nil then
		best = refuse(needsHands, body.CFrame)
		uses = if best then { best } else {}
	end
	local marks: { Button.Mark } = {}
	for _, use in uses do
		local isBest = use == best
		table.insert(marks, {
			Use = use,
			IsBest = isBest,
			Tap = function()
				if not isBest then
					tapped = { Key = use.Key, Until = os.clock() + TAP_TIME }
					refresh()
				elseif use.Hold == nil then
					press()
					task.delay(TAP_HOLD, letGo)
				end
			end,
			Down = function(input: InputObject)
				if isBest and use.Hold then
					finger = input
					press()
				end
			end,
		})
	end
	Button:Show(marks)
end

local function updatePace(dt: number)
	local humanoid = humanoidOfPlayer()
	if humanoid then
		Pace:Update(dt, humanoid, state)
	end
end

-- Fills the button that is held, and does what it says once it is full.
local function updateHold(dt: number)
	local use = best
	if longPress:Update(dt, if use then use.Key else nil) and use then
		-- What a system does then may wait, and this loop must not.
		task.spawn(act, use)
	end
	Button:SetHold(longPress:Filled(), os.clock() < hintUntil)
end

local function look(dt: number)
	updateState()
	refresh()
	updatePace(dt)
end

--[[
	Leaves a use that the server added away on this device for as long as isHidden
	says so, such as the job board for somebody who has its letters.
]]
function Module:HideWhen(id: string, isHidden: () -> boolean)
	Uses.hideWhen(id, isHidden)
end

--[[
	Changes what uses of the server's say on this device. kind is what stands before
	the colon in their ids, such as "pour" in "pour:4ldqpds.1". change gets each of
	them that is in reach, and gives it back as this player sees it, or nil to leave
	it away.
]]
function Module:Change(kind: string, change: (use: Use) -> Use?)
	Uses.change(kind, change)
end

--[[
	Puts what a system lets the player use right now on the list, in place of
	what the same system had there. An empty list takes it all away. The next look
	shows it, a tenth of a second later at most.
]]
function Module:Offer(who: string, uses: { Use })
	offered[who] = uses
end

--[[
	Says what the player is doing, until the same who says something else, or nil
	when it is over. The strongest state of all systems counts. Sitting and Down
	need no word: the device sees them.
]]
function Module:SetState(who: string, newState: StateRules.State?)
	if said[who] ~= newState then
		said[who] = newState
		borrow()
		updateState()
		refresh()
	end
end

function Module:GetState(): StateRules.State
	return state
end

--[[
	Sets who knows what the player holds, by its name in a sentence, such as
	"battery". Where a use needs empty hands, the button then says "Put the battery
	down first".
]]
function Module:SetHandsReader(reader: () -> string?)
	readHands = reader
end

--[[
	Keeps the button off this much of the top right corner of the screen, before
	the screen's scale, for a list that is open there. Vector2.zero is no list.
]]
function Module:KeepOff(size: Vector2)
	Button:KeepOff(size)
end

--[[
	Keeps the button off this card at the left of the screen while it is visible.
]]
function Module:KeepOffCard(card: GuiObject)
	Button:KeepOffCard(card)
end

--[[
	Lets the keys of a context work in these states, and only then.
]]
function Module:AddKeys(context: InputContext, states: { StateRules.State })
	Keys:Add(context, states)
end

local function holdRun(isHeld: boolean)
	Pace:HoldRun(isHeld)
	updatePace(0)
end

local function pressRun()
	Pace:PressRun()
	updatePace(0)
end

-- A key that comes up in another window, or behind Roblox's menu, never comes up
-- in the game, and the player would run on by themselves.
local function letGoOfAll()
	Keys:LetGo()
	letGo()
	holdRun(false)
end

local function connectKeys()
	local actions = Keys:Actions()
	actions.Use.Pressed:Connect(press)
	actions.Use.Released:Connect(letGo)
	actions.Run.Pressed:Connect(function()
		holdRun(true)
	end)
	actions.Run.Released:Connect(function()
		holdRun(false)
	end)
	actions.RunOn.Pressed:Connect(pressRun)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if finger and isSamePress(input, finger) then
			letGo()
		end
	end)
	UserInputService.WindowFocusReleased:Connect(letGoOfAll)
	UserInputService.GamepadDisconnected:Connect(letGoOfAll)
	GuiService.MenuOpened:Connect(letGoOfAll)
end

function Module:Start()
	-- Roblox's list of players hangs in the top right corner, over our buttons
	-- there. Its Friends and Global boards are views of the same list, so the
	-- board of lap times (file 00, section 7.11) needs it on again.
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	connectKeys()
	Uses.watchPrompts(refresh)
	task.spawn(function()
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		Button:SetUp(playerGui)
		RunButton:Mount(playerGui, pressRun)
		RobloxThumbs:Watch(playerGui)
		SchedulerSharedService:Every("UseLook", LOOK_HZ, look)
		SchedulerSharedService:Every("UseHold", HOLD_HZ, updateHold)
	end)
end

return Module
