--!strict

const Players = game:GetService("Players")
const UserInputService = game:GetService("UserInputService")
const Workspace = game:GetService("Workspace")

const Bolting = require("@game/ServerScriptService/Modules/Shared/Sim/Bolting")
const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const Feedback = require("@self/Feedback")
const FitRules = require("./FitRules")
const Ghost = require("@self/Ghost")
const Hud = require("@self/Hud")
const Inputs = require("@self/Inputs")
const Markers = require("@self/Markers")
const PartConfig = require("./PartConfig")
const PartSharedService = require("./PartSharedService")
const PartWorld = require("@self/PartWorld")
const WorkMode = require("@self/WorkMode")

-- Times a second the client looks at what is in reach.
const LOOK_HZ = 10
-- How much looking away from a thing counts against it, in studs.
const LOOK_WEIGHT = 4
-- How near a slot must be to say that a part does not go there.
const WRONG_REACH = 4
-- Seconds between two asks of the same kind, so a double tap is one ask.
const ASK_GAP = 0.3

const GREEN = Color3.fromRGB(94, 214, 112)
const ORANGE = Color3.fromRGB(255, 160, 56)
const RED = Color3.fromRGB(240, 84, 76)
const BLUE = Color3.fromRGB(86, 156, 255)

--[[
	Something the player can do right here, with its marker.
]]
type Offer = {
	Key: string,
	Place: Attachment | BasePart,
	At: Vector3,
	Text: string,
	Color: Color3,
	Act: () -> (),
}

--[[
	The player's side of parts: it finds what is in reach, shows it, and asks
	the server. What it shows comes from the server's attributes, so it is
	never ahead of the server except in Work mode's turning bolts.
]]
local Module = {}

const localPlayer = Players.LocalPlayer

local offer: Offer? = nil
local carriedUid: string? = nil
local lastAsk = 0
-- The part this player just fitted, while it may be taken back.
local undoUid: string? = nil
local undoUntil = 0

local function rootOfPlayer(): BasePart?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return humanoid.RootPart
end

-- Sends a request, unless the last one just left.
local function ask(name: string, ...: any)
	local now = os.clock()
	if now - lastAsk >= ASK_GAP then
		lastAsk = now
		NetClientService:Fire(name, ...)
	end
end

local function findCarried(items: { PartWorld.Item }): PartWorld.Item?
	local hands = PartSharedService:AtHands(localPlayer.UserId)
	for _, item in items do
		if item.At == hands then
			return item
		end
	end
	return nil
end

-- How far something is, as if things the player does not look at were
-- farther away.
local function weigh(at: Vector3, from: Vector3): number
	local way = at - from
	local look = Workspace.CurrentCamera.CFrame.LookVector
	local flatWay = Vector3.new(way.X, 0, way.Z)
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatWay.Magnitude < 0.1 or flatLook.Magnitude < 0.1 then
		return way.Magnitude
	end
	return way.Magnitude + (1 - flatWay.Unit:Dot(flatLook.Unit)) * LOOK_WEIGHT
end

local function setMode(mode: Hud.Mode)
	if Hud.Mode() == mode then
		return
	end
	Hud.Mode(mode)
	if mode == "Working" then
		Inputs.use(Inputs.WorkMode)
	elseif mode == "Carrying" then
		Inputs.use(Inputs.Carrying)
	else
		Inputs.use(Inputs.OnFoot)
	end
end

-- Roblox's own walking controls and the player's body, which would both be
-- in the way of the close camera.
local function setBody(isWorking: boolean)
	local scripts = localPlayer:FindFirstChildOfClass("PlayerScripts")
	local playerModule = if scripts then scripts:FindFirstChild("PlayerModule") else nil
	if playerModule and playerModule:IsA("ModuleScript") then
		local controls = (require(playerModule) :: any):GetControls()
		if isWorking then
			controls:Disable()
		else
			controls:Enable()
		end
	end
	local character = localPlayer.Character
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = if isWorking then 1 else 0
			end
		end
	end
end

local function openWork(item: PartWorld.Item)
	local carUid, slotId = item.CarUid, item.SlotId
	if carUid == nil or slotId == nil then
		return
	end
	-- The slots of one corner of the car, such as the wheel and what it sits
	-- on, are one spot to work on.
	local spot = { slotId }
	local side = string.match(slotId, "_([fr][lr])$")
	if side then
		for _, slot in Parts.SlotList do
			if slot.Id ~= slotId and string.match(slot.Id, `_{side}$`) then
				table.insert(spot, slot.Id)
			end
		end
	end
	local isOpen = WorkMode.open(carUid, spot, function()
		setBody(false)
		setMode("OnFoot")
	end)
	if isOpen then
		Markers.show({})
		Ghost.hide()
		offer = nil
		setBody(true)
		setMode("Working")
	end
end

-- Asks to fit the part, and opens Work mode on it once the server has.
local function fit(item: PartWorld.Item, slotId: string)
	if os.clock() - lastAsk < ASK_GAP then
		return
	end
	item.Model:GetAttributeChangedSignal("At"):Once(function()
		for _, now in PartWorld.items() do
			if now.Uid == item.Uid and now.SlotId == slotId then
				undoUid = now.Uid
				undoUntil = os.clock() + PartConfig.UNDO_TIME
				Feedback.fitted()
				openWork(now)
			end
		end
	end)
	ask("FitPart", item.Uid, slotId)
end

local function offersOnFoot(
	items: { PartWorld.Item },
	cars: { PartWorld.Car },
	from: Vector3
): { Offer }
	local offers: { Offer } = {}
	for _, item in items do
		local at = item.Root.Position
		if (at - from).Magnitude > PartConfig.OFFER_REACH then
			continue
		end
		if item.At == PartSharedService.IN_WORLD then
			table.insert(offers, {
				Key = item.Uid,
				Place = item.Root,
				At = at,
				Text = `Pick up {string.lower(PartSharedService:PartName(item.Type))}`,
				Color = BLUE,
				Act = function()
					ask("PickUp", item.Uid)
				end,
			})
		elseif item.CarUid and item.SlotId then
			local slotId = item.SlotId
			for _, car in cars do
				if car.Uid == item.CarUid and #FitRules.sitsOn(slotId, car.IsFilled) == 0 then
					table.insert(offers, {
						Key = item.Uid,
						Place = item.Root,
						At = at,
						Text = `Work on {string.lower(PartSharedService:SlotName(slotId))}`,
						Color = BLUE,
						Act = function()
							openWork(item)
						end,
					})
				end
			end
		end
	end
	return offers
end

-- What a slot offers to the part in the player's hands.
local function offerSlot(item: PartWorld.Item, car: PartWorld.Car, point: Attachment): Offer
	local slotId = point.Name
	local answer, first = FitRules.check(item.Type, slotId, car.IsFilled)
	local name = PartSharedService:PartName(item.Type)
	local new: Offer = {
		Key = `{car.Uid}:{slotId}:{answer}`,
		Place = point,
		At = point.WorldPosition,
		Text = "",
		Color = RED,
		Act = Feedback.denied,
	}
	if answer == "Fits" then
		new.Text = `Fit {string.lower(name)}`
		new.Color = GREEN
		new.Act = function()
			fit(item, slotId)
		end
	elseif answer == "Blocked" and first then
		new.Text = `{PartSharedService:SlotName(first)} goes on first`
		new.Color = ORANGE
	elseif answer == "Taken" then
		new.Text = "✕ This spot is taken"
	else
		new.Text = `✕ {name} does not go here`
	end
	return new
end

-- The best slot near a carried part, with its ghost.
local function offersCarrying(
	item: PartWorld.Item,
	cars: { PartWorld.Car },
	from: Vector3
): { Offer }
	local best: { Point: Attachment, Car: PartWorld.Car, Weight: number }? = nil
	local part = Parts.Types[item.Type]
	for _, car in cars do
		for _, point in car.Root:GetChildren() do
			if not point:IsA("Attachment") or part == nil then
				continue
			end
			local isOwn = table.find(part.Slots, point.Name) ~= nil
			local distance = (point.WorldPosition - from).Magnitude
			if distance > (if isOwn then PartConfig.GHOST_REACH else WRONG_REACH) then
				continue
			end
			-- A slot the part goes in always comes before one it does not.
			local weight = weigh(point.WorldPosition, from) + (if isOwn then 0 else 100)
			if best == nil or weight < best.Weight then
				best = { Point = point, Car = car, Weight = weight }
			end
		end
	end
	if best == nil then
		Ghost.hide()
		return {}
	end
	local new = offerSlot(item, best.Car, best.Point)
	if new.Color == RED then
		Ghost.hide()
	else
		Ghost.show(new.Key, item.Model, best.Point, new.Color)
	end
	return { new }
end

-- Shows the offers, with words on the best one, which the key uses.
local function showOffers(offers: { Offer }, from: Vector3)
	local best: Offer? = nil
	local bestWeight = math.huge
	for _, new in offers do
		local weight = weigh(new.At, from)
		if weight < bestWeight then
			best = new
			bestWeight = weight
		end
	end
	offer = best
	local hint = if Inputs.isTouch() then "" elseif Inputs.isGamepad() then "X" else "E"
	local markers: { Markers.Marker } = {}
	for _, new in offers do
		table.insert(markers, {
			Key = new.Key,
			Place = new.Place,
			Text = new.Text,
			Hint = hint,
			Color = new.Color,
			IsNear = new == best,
			Tap = new.Act,
		})
	end
	Markers.show(markers)
end

-- The title, bolt score and buttons of Work mode.
local function updateWork(items: { PartWorld.Item })
	local open = WorkMode.refresh()
	local item = open[1]
	if item == nil or findCarried(items) then
		WorkMode.close()
		return
	end
	local score = Bolting.score(item.Bolts)
	Hud.Title(PartSharedService:SlotName(item.SlotId or ""))
	Hud.Score(score)
	Hud.State(Bolting.state(item.Bolts))
	Hud.CanLiftOff(score == 0)
	Hud.UndoLeft(if item.Uid == undoUid then math.max(0, math.ceil(undoUntil - os.clock())) else 0)
end

local function look()
	debug.profilebegin("PartLook")
	Hud.IsTouch(Inputs.isTouch())
	Hud.IsGamepad(Inputs.isGamepad())
	local items = PartWorld.items()
	local root = rootOfPlayer()
	if WorkMode.isOpen() then
		if root then
			updateWork(items)
		else
			WorkMode.close()
		end
	elseif root == nil then
		Ghost.hide()
		Markers.show({})
		offer = nil
	else
		local carried = findCarried(items)
		local from = root.Position
		local uid = if carried then carried.Uid else nil
		if uid ~= carriedUid then
			if uid then
				Feedback.pickUp()
			end
			carriedUid = uid
		end
		local cars = PartWorld.cars(items)
		if carried then
			Hud.Title(PartSharedService:PartName(carried.Type))
			setMode("Carrying")
			showOffers(offersCarrying(carried, cars, from), from)
		else
			setMode("OnFoot")
			Ghost.hide()
			showOffers(offersOnFoot(items, cars, from), from)
		end
	end
	debug.profileend()
end

local function useOffer()
	if offer then
		offer.Act()
	end
end

-- Asks for the open part back in the hands: right after fitting it, or when
-- all its bolts are loose.
local function takeOff()
	local item = WorkMode.refresh()[1]
	if item and item.CarUid and item.SlotId then
		ask("RemovePart", item.CarUid, item.SlotId)
	end
end

local function undo()
	if Hud.UndoLeft() > 0 then
		takeOff()
	end
end

local function liftOff()
	if Hud.CanLiftOff() then
		takeOff()
	end
end

local function drop()
	if carriedUid then
		Feedback.drop()
		ask("Drop", false)
	end
end

local function pickTool(toolId: string)
	Hud.Tool(toolId)
	NetClientService:Fire("PickUp", toolId)
end

function Module:Start()
	Feedback.setUp()
	Hud.mount({
		Back = WorkMode.close,
		Drop = drop,
		Undo = undo,
		LiftOff = liftOff,
		PickTool = pickTool,
	})
	WorkMode.setUp()
	Inputs.Use.Pressed:Connect(useOffer)
	Inputs.Fit.Pressed:Connect(useOffer)
	Inputs.Drop.Pressed:Connect(drop)
	Inputs.Leave.Pressed:Connect(WorkMode.close)
	Inputs.LiftOff.Pressed:Connect(liftOff)
	Inputs.Undo.Pressed:Connect(undo)
	Inputs.use(Inputs.OnFoot)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(look)
	SchedulerSharedService:Every("PartLook", LOOK_HZ, look)
end

return Module
