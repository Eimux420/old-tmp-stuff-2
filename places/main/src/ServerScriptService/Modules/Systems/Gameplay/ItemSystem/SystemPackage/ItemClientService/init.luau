--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)

const BackDoor = require("@self/_BackDoor")
const BoxList = require("@self/_BoxList")
const ItemOffers = require("@self/_ItemOffers")
const ItemWorld = require("./ItemWorld")

--[[
	The player's hands: it finds what they can pick up, load, open or take out
	right here, puts it on UseSystem's list, and asks the server. What it shows comes
	from the server's attributes, so it is never ahead of the server.
]]
local Module = {
	-- The player got something in their hands, asked to put it down or load it,
	-- or pressed a button that says why it can't.
	Took = Signal.new() :: Signal.Signal<>,
	PutAway = Signal.new() :: Signal.Signal<>,
	Refused = Signal.new() :: Signal.Signal<>,
}

-- Who puts things on UseSystem's list, and says that the player carries.
const WHO = "Items"
-- Who says that the player reads the list of a box.
const READER = "BoxList"
-- Times a second the device looks at what is in reach.
const LOOK_HZ = 10
-- Seconds between two asks, so a double tap is one ask.
const ASK_GAP = 0.3

const localPlayer = Players.LocalPlayer

-- What the player carries, as the last look saw it
local carried: ItemWorld.Thing? = nil
local lastAsk = 0
-- The place of the box whose list is on the screen, such as box:abc.motor
local openBox: string? = nil

-- The root part of a player who is on their feet. Whoever has fainted isn't.
-- Roblox can leave SeatPart set after somebody got up, so this goes by Sit.
local function bodyOfPlayer(): BasePart?
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Sit or UseClientService:GetState() == "Down" then
		return nil
	end
	return humanoid.RootPart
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

local function closeBox()
	if openBox then
		openBox = nil
		BoxList:Hide()
		UseClientService:SetState(READER, nil)
	end
end

-- Keeps the list on the screen to what is in the box now. It goes away with the
-- box, and once the player is too far from it, or has a thing out of it.
local function followBox(offers: { ItemOffers.Offer }, boxes: { ItemWorld.Box })
	for _, offer in offers do
		-- There is one offer for each box in reach, and it says "Empty" once
		-- nothing is left.
		if offer.At == openBox and offer.Kind == "Open" then
			for _, box in boxes do
				if Places.inBox(box.Id) == openBox then
					BoxList:Show(box.Title, box.Inside)
					return
				end
			end
		end
	end
	closeBox()
end

local function act(offer: ItemOffers.Offer)
	if offer.Kind == "PickUp" then
		ask("PickUp", offer.Uid)
	elseif offer.Kind == "Take" then
		ask("Take", offer.Uid, offer.At)
	elseif offer.Kind == "Store" then
		if ask("Store", offer.Uid, offer.At) then
			Module.PutAway:Fire()
		end
	elseif offer.Kind == "Open" then
		openBox = offer.At
		-- The second tap of a double one can land on a thing in the list.
		lastAsk = os.clock()
		UseClientService:SetState(READER, "Reading")
	else
		Module.Refused:Fire()
	end
end

local function show(offers: { ItemOffers.Offer }, isCarrying: boolean)
	local uses: { UseClientService.Use } = {}
	for _, offer in offers do
		table.insert(uses, {
			Key = offer.Key,
			Place = offer.Place,
			Text = offer.Text,
			Note = offer.Note,
			Look = offer.Look,
			WithFullHands = isCarrying,
			Press = function()
				act(offer)
			end,
		})
	end
	UseClientService:Offer(WHO, uses)
end

local function findCarried(things: { ItemWorld.Thing }): ItemWorld.Thing?
	local mine = Places.inHands(localPlayer.UserId)
	for _, thing in things do
		if thing.At == mine then
			return thing
		end
	end
	return nil
end

local function lookFrom(from: Vector3)
	local things = ItemWorld.things(from)
	local vehicles = ItemWorld.vehicles(from)
	local held = findCarried(things)
	local isNew = held ~= nil and (carried == nil or carried.Uid ~= held.Uid)
	carried = held
	UseClientService:SetState(WHO, if held then "Carrying" else nil)
	if held then
		closeBox()
		show(ItemOffers.carrying(held, things, vehicles, from), true)
	else
		local boxes = ItemWorld.boxes(from)
		local offers = ItemOffers.atBoxes(boxes, from)
		if openBox then
			followBox(offers, boxes)
		end
		local loose = ItemOffers.onFoot(things, vehicles, from)
		show(table.move(loose, 1, #loose, #offers + 1, offers), false)
	end
	BackDoor.lookInto(ItemOffers.open(vehicles, from))
	if isNew then
		Module.Took:Fire()
	end
end

local function look()
	debug.profilebegin("ItemLook")
	local body = bodyOfPlayer()
	if body then
		lookFrom(body.Position)
	else
		-- The server puts down what a dead player carries.
		carried = nil
		closeBox()
		UseClientService:Offer(WHO, {})
		BackDoor.lookInto(nil)
	end
	debug.profileend()
end

--[[
	What the player carries, or nil.
]]
function Module:GetCarried(): ItemWorld.Thing?
	return carried
end

--[[
	Asks the server to put down what the player carries. The button on the screen
	calls it too.
]]
function Module:Drop()
	if carried and ask("Drop", false) then
		Module.PutAway:Fire()
	end
end

-- An action on Q and the gamepad's B, which always mean "put away".
local function newPutAway(name: string): (InputContext, InputAction)
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = 600
	context.Enabled = false
	local action = Instance.new("InputAction")
	action.Name = "PutAway"
	action.Type = Enum.InputActionType.Bool
	for _, key in { Enum.KeyCode.Q, Enum.KeyCode.ButtonB } do
		local binding = Instance.new("InputBinding")
		binding.Name = key.Name
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	context.Parent = ReplicatedStorage
	return context, action
end

local function connectKeys()
	local carrying, drop = newPutAway("ItemsCarrying")
	UseClientService:AddKeys(carrying, { "Carrying" })
	drop.Pressed:Connect(function()
		Module:Drop()
	end)
	local reading, close = newPutAway("ItemsReading")
	UseClientService:AddKeys(reading, { "Reading" })
	close.Pressed:Connect(closeBox)
end

function Module:Start()
	connectKeys()
	BoxList:Mount(localPlayer:WaitForChild("PlayerGui"), {
		Take = function(uid: string)
			if openBox then
				ask("Take", uid, openBox)
			end
		end,
		Close = closeBox,
	})
	SchedulerSharedService:Every("ItemLook", LOOK_HZ, look)
end

return Module
