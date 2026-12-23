--!strict

const Players = game:GetService("Players")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")
const ItemClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemClientService"
)
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const UseLooks =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseLooks")

const Feedback = require("@self/_Feedback")
const Ghost = require("@self/_Ghost")
const HiddenBody = require("@self/_HiddenBody")
const Hud = require("@self/_Hud")
const HudState = require("@self/_HudState")
const Inputs = require("@self/_Inputs")
const Offers = require("@self/_Offers")
const PartConfig = require("./PartConfig")
const PartSharedService = require("./PartSharedService")
const PartWorld = require("@self/_PartWorld")
const TightenAll = require("@self/_TightenAll")
const Turning = require("@self/_Turning")
const WaitingWork = require("@self/_WaitingWork")
const WalkView = require("@self/_WalkView")
const WorkMarks = require("@self/_WorkMarks")
const WorkMode = require("@self/_WorkMode")

--[[
	The player's side of the parts on a car: it finds what is in reach, puts it
	on UseSystem's list, and asks the server. Picking up and putting down is
	ItemClientService's. What it shows comes from the server's
	attributes, so it is never ahead of the server except in Work mode's turning
	bolts.
]]
local Module = setmetatable({}, PartSharedService)

-- Who puts parts on UseSystem's list, and says that the player bolts.
const WHO = "Parts"
-- Times a second the client looks at what is in reach.
const LOOK_HZ = 10
-- Seconds between two asks, so a double tap is one ask.
const ASK_GAP = 0.3
-- Seconds after a switch of tools when the server's answer is here for sure.
const SWITCH_TIME = 1
-- Seconds that View does nothing after a seat. It comes up under a finger that
-- has just tapped "Get out", and a quick finger taps twice.
const VIEW_PAUSE = 0.5

const MODES: { [StateRules.State]: HudState.Mode } = {
	Walking = "OnFoot",
	Carrying = "Carrying",
	Bolting = "Working",
	Sitting = "Away",
	Reading = "Away",
	Down = "Away",
}

const localPlayer = Players.LocalPlayer

local carriedUid: string? = nil
local lastAsk = 0
local lastSwitch = 0
-- When the player last got out of a seat, or came back to life.
local backAt = 0
-- Hears the server's answer to the last ask to fit a part.
local fitAnswer: RBXScriptConnection? = nil
-- The part this player fitted last, and until when they may take it back.
local undoUid: string? = nil
local undoUntil = 0
-- The part that Undo would take back right now, and the one Work mode is on.
local undoPart: PartWorld.CarPart? = nil
local workPart: PartWorld.CarPart? = nil

-- The root part of a player who is on their feet. Whoever has fainted isn't, so
-- Work mode closes. Roblox can leave SeatPart set after somebody got up.
local function bodyOfPlayer(): BasePart?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Sit or UseClientService:GetState() == "Down" then
		return nil
	end
	return humanoid.RootPart
end

local function isInReach(carPart: PartWorld.CarPart, from: Vector3): boolean
	return (carPart.Root.Position - from).Magnitude <= PartConfig.Reach
end

-- Sends a request, unless the last one just left, or the player sat down since
-- the last look. Gives whether it did.
local function ask(name: string, ...: any): boolean
	if bodyOfPlayer() == nil or os.clock() - lastAsk < ASK_GAP then
		return false
	end
	lastAsk = os.clock()
	NetClientService:Fire(name, ...)
	return true
end

local function useTool(toolId: string)
	HudState.Tool(toolId)
	Turning:UseTool(toolId)
end

-- Net drops a switch when a player makes too many in a row. Then the tool the
-- server knows of is the one in hand.
local function checkTool()
	local toolId = localPlayer:GetAttribute("Tool")
	local isSettled = os.clock() - lastSwitch > SWITCH_TIME
	if isSettled and typeof(toolId) == "string" and toolId ~= HudState.Tool() then
		useTool(toolId)
	end
end

local function onStateChanged(state: StateRules.State)
	local mode = MODES[state]
	if HudState.Mode() == "Away" and mode ~= "Away" then
		backAt = os.clock()
	end
	HudState.Mode(mode)
end

local function stopOffering()
	UseClientService:Offer(WHO, {})
	Ghost:Hide()
end

local function openWork(carPart: PartWorld.CarPart)
	local body = bodyOfPlayer()
	local carUid, slotId = carPart.CarUid, carPart.SlotId
	if body == nil or carUid == nil or slotId == nil then
		return
	end
	local carParts = PartWorld.carParts(body.Position)
	local cars = PartWorld.cars(carParts, body.Position)
	local spot = { CarUid = carUid, SlotIds = PartSharedService:AreaOf(slotId) }
	local isOpen = WorkMode:Open(spot, carParts, cars, function()
		workPart = nil
		HiddenBody:Show()
		UseClientService:SetState(WHO, nil)
	end)
	if isOpen then
		stopOffering()
		-- A tight part can only be loosened.
		HudState.Way(if Bolting.score(carPart.Bolts) == 1 then "Loosen" else "Tighten")
		UseClientService:SetState(WHO, "Bolting")
		HiddenBody:Hide()
	end
end

-- Asks to fit the part, and opens Work mode on it once the server has.
local function fit(carPart: PartWorld.CarPart, slotId: string)
	if not ask("FitPart", carPart.Uid, slotId) then
		return
	end
	if fitAnswer then
		fitAnswer:Disconnect()
	end
	fitAnswer = carPart.Model:GetAttributeChangedSignal("At"):Once(function()
		local fitted = PartWorld.find(PartWorld.carParts(carPart.Root.Position), carPart.Uid)
		if fitted and fitted.SlotId == slotId then
			undoUid = fitted.Uid
			undoUntil = os.clock() + PartConfig.UndoTime
			Feedback:Fitted()
			openWork(fitted)
		end
	end)
end

local function isTurnedByOther(carPart: PartWorld.CarPart): boolean
	for bolt = 1, #carPart.Bolts do
		if PartWorld.isTaken(carPart, bolt) then
			return true
		end
	end
	return false
end

-- Asks for a part on a car, back in the hands.
local function takeOff(carPart: PartWorld.CarPart)
	local body = bodyOfPlayer()
	if body == nil then
		return
	elseif not isInReach(carPart, body.Position) then
		Feedback:Refuse("You are too far away from it")
	elseif isTurnedByOther(carPart) then
		Feedback:Refuse("Someone else has a bolt of it")
	else
		ask("RemovePart", carPart.CarUid, carPart.SlotId)
	end
end

local function act(chosen: Offers.Offer)
	local kind: Offers.Kind = chosen.Kind
	if kind == "Work" then
		openWork(chosen.CarPart)
	elseif kind == "LiftOff" then
		takeOff(chosen.CarPart)
	elseif kind == "Fits" then
		fit(chosen.CarPart, chosen.SlotId)
	elseif kind == "Blocked" or kind == "Taken" or kind == "Wrong" then
		-- The button says why already.
		Feedback:Denied()
	else
		exhaustiveMatch(kind)
	end
end

-- Puts these on the list, for empty hands or for the part in them.
local function show(offers: { Offers.Offer }, isCarrying: boolean)
	local uses: { UseClientService.Use } = {}
	for _, offer in offers do
		table.insert(uses, {
			Key = offer.Key,
			Place = offer.Place,
			Text = offer.Text,
			Look = offer.Look,
			Weight = offer.Weight,
			WithFullHands = isCarrying,
			Press = function()
				act(offer)
			end,
		})
	end
	UseClientService:Offer(WHO, uses)
end

local function showCarrying(carPart: PartWorld.CarPart, cars: { PartWorld.Car }, from: Vector3)
	local offer = Offers.carrying(carPart, cars, from)
	if offer == nil or offer.Look == "Refused" or not offer.Place:IsA("Attachment") then
		Ghost:Hide()
	else
		Ghost:Show(offer.Key, carPart.Model, offer.Place, UseLooks.Colours[offer.Look])
	end
	show(if offer then { offer } else {}, true)
end

-- Says what the player learned when a fit has counted (file 01, section 5.4).
local function announceKnowHow(fits: number)
	if fits == PartConfig.FitsForSizes then
		HudState:Announce("New: the rings show the bolt sizes.")
	elseif fits == PartConfig.FitsForAll then
		HudState:Announce("New: Tighten all works on this part.")
	end
end

-- The title, bolt score and buttons of Work mode.
local function showWork(carPart: PartWorld.CarPart)
	local score = Bolting.score(carPart.Bolts)
	local fits = PartSharedService:FitsOf(localPlayer, carPart.Type)
	if workPart and workPart.Uid == carPart.Uid then
		if score == 1 and HudState.Score() < 1 then
			Feedback:Done()
		end
		if fits > HudState.Fits() then
			announceKnowHow(fits)
		end
	end
	workPart = carPart
	HudState.Title(PartSharedService:SlotName(carPart.SlotId or ""))
	HudState.Score(score)
	HudState.State(Bolting.state(carPart.Bolts))
	HudState.CanLiftOff(score == 0)
	HudState.Fits(fits)
end

-- Whether something came before the bolts, such as a door that somebody shut. A
-- loose part keeps its bolts free, and the word of that can come a moment after
-- the part was fitted.
local function isCovered(carPart: PartWorld.CarPart, cars: { PartWorld.Car }): boolean
	for _, car in cars do
		if car.Uid == carPart.CarUid and carPart.SlotId then
			return car.IsCovered(carPart.SlotId) and Bolting.score(carPart.Bolts) == 1
		end
	end
	return false
end

local function updateWork(carParts: { PartWorld.CarPart }, cars: { PartWorld.Car }, from: Vector3)
	local carPart = WorkMode:Refresh(carParts, cars)[1]
	if carPart == nil or carriedUid or isCovered(carPart, cars) then
		WorkMode:Close()
	elseif not isInReach(carPart, from) then
		WorkMode:Close()
		HudState:Say("You are too far away now")
	else
		showWork(carPart)
	end
end

-- The part that Undo would take back. In Work mode it has to be the part that
-- is open, as the buttons there are about that one.
local function findUndoPart(
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car },
	now: number
): PartWorld.CarPart?
	local carPart = if now < undoUntil then PartWorld.find(carParts, undoUid) else nil
	if carPart == nil or carPart.SlotId == nil or carriedUid then
		return nil
	end
	for _, car in cars do
		if car.Uid == carPart.CarUid and car.IsHeld(carPart.SlotId) then
			return nil
		end
	end
	return if workPart == nil or workPart.Uid == carPart.Uid then carPart else nil
end

-- The small wrenches. In Work mode the rings show what to do, and somebody who
-- reads or sits does not look for work.
local function showMarks(
	carParts: { PartWorld.CarPart },
	cars: { PartWorld.Car },
	from: Vector3,
	carriedType: string?
)
	local mode = HudState.Mode()
	local isLooking = mode == "OnFoot" or mode == "Carrying"
	WorkMarks:Show(if isLooking then WaitingWork.find(carParts, cars, from, carriedType) else {})
end

local function lookFrom(from: Vector3)
	local carParts = PartWorld.carParts(from)
	local cars = PartWorld.cars(carParts, from)
	local carried: PartWorld.CarPart? = nil
	for _, carPart in carParts do
		if carPart.At == PartSharedService:AtHands(localPlayer.UserId) then
			carried = carPart
		end
	end
	carriedUid = if carried then carried.Uid else nil
	HudState.CardOf(if carried then carried.Type else "")
	showMarks(carParts, cars, from, if carried then carried.Type else nil)

	if WorkMode:IsOpen() then
		updateWork(carParts, cars, from)
	end
	local now = os.clock()
	undoPart = findUndoPart(carParts, cars, now)
	HudState.UndoLeft(if undoPart then math.ceil(undoUntil - now) else 0)
	if WorkMode:IsOpen() then
		return
	elseif carried then
		HudState.Title(PartSharedService:PartName(carried.Type))
		showCarrying(carried, cars, from)
	else
		Ghost:Hide()
		show(Offers.onFoot(carParts, cars, from), false)
	end
end

local function look()
	debug.profilebegin("PartLook")
	local body = bodyOfPlayer()
	if body then
		lookFrom(body.Position)
	else
		carriedUid = nil
		undoPart = nil
		WorkMode:Close()
		WorkMarks:Show({})
		stopOffering()
		HudState.UndoLeft(0)
	end
	checkTool()
	debug.profileend()
end

local function undo()
	if undoPart then
		takeOff(undoPart)
	else
		Feedback:Refuse(`Undo works for {PartConfig.UndoTime} seconds after you fit a part`)
	end
end

-- During the Undo time a second press on the key that fitted the part would
-- take it off again.
local function liftOff()
	if workPart == nil then
		return
	elseif undoPart then
		Feedback:Refuse("Use Undo to take it off again")
	elseif not HudState.CanLiftOff() then
		Feedback:Refuse("Loosen all its bolts first")
	else
		takeOff(workPart)
	end
end

local function drop()
	ItemClientService:Drop()
end

local function connectHands()
	ItemClientService.Took:Connect(function()
		Feedback:PickUp()
	end)
	ItemClientService.PutAway:Connect(function()
		Feedback:Drop()
	end)
	ItemClientService.Refused:Connect(function()
		Feedback:Denied()
	end)
end

local function pickTool(toolId: string)
	useTool(toolId)
	lastSwitch = os.clock()
	NetClientService:Fire("PickUp", toolId)
end

local function pickNextTool()
	for index, tool in PartConfig.Tools do
		if tool.Id == HudState.Tool() then
			pickTool(PartConfig.Tools[index % #PartConfig.Tools + 1].Id)
			return
		end
	end
end

local function leaveWork()
	WorkMode:Close()
	look()
end

local function switchView()
	if os.clock() - backAt >= VIEW_PAUSE then
		WalkView:SetBehind(not WalkView:IsBehind())
	end
end

local function connectInputs()
	local actions = Inputs:Actions()
	actions.SwitchView.Pressed:Connect(switchView)
	actions.UndoOnFoot.Pressed:Connect(undo)

	actions.Leave.Pressed:Connect(leaveWork)
	actions.LiftOff.Pressed:Connect(liftOff)
	actions.Undo.Pressed:Connect(undo)
	actions.TightenAll.Pressed:Connect(function()
		TightenAll:Press()
	end)
	actions.TightenAll.Released:Connect(function()
		if TightenAll:LetGo() then
			TightenAll:Explain()
		end
	end)
	actions.UndoOrAll.Pressed:Connect(function()
		TightenAll:Press()
	end)
	actions.UndoOrAll.Released:Connect(function()
		if TightenAll:LetGo() then
			undo()
		end
	end)
	for index, action in actions.Tools do
		action.Pressed:Connect(function()
			pickTool(PartConfig.Tools[index].Id)
		end)
	end
	actions.NextTool.Pressed:Connect(pickNextTool)
end

local function buildScreen(playerGui: Instance)
	Hud:Mount(playerGui, {
		Back = leaveWork,
		Drop = drop,
		Undo = undo,
		LiftOff = liftOff,
		PickTool = pickTool,
		PressAll = function(input: InputObject)
			TightenAll:Press(input)
		end,
		SwitchView = switchView,
	})
	WorkMode:SetUp(playerGui)
end

function Module:Start()
	Feedback:SetUp()
	connectInputs()
	connectHands()
	onStateChanged(UseClientService:GetState())
	UseClientService.StateChanged:Connect(onStateChanged)
	task.spawn(function()
		buildScreen(localPlayer:WaitForChild("PlayerGui"))
		WalkView:SetBehind(false)
		SchedulerSharedService:Every("PartLook", LOOK_HZ, look)
	end)
end

return Module
