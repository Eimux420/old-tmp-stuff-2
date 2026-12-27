--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const StarterPlayer = game:GetService("StarterPlayer")

const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")

const SpeedRules = require("./SpeedRules")
const StateRules = require("./StateRules")
const UseSharedService = require("./UseSharedService")
const takeOverPrompts = require("./takeOverPrompts")

const USE, PLAYER = UseSharedService.UseAttributes, UseSharedService.PlayerAttributes

--[[
	Everything players can use in the world, what each of them is doing, and how
	much slower they walk. A player's device shows the button and asks. The
	server checks again before anything happens, and drops what is not possible
	without an answer.
]]
local Module = {}

-- Studs a player can have moved since their device asked. With the usual reach
-- of 7 that makes 10 (file 04, section 3.5).
const SLACK = 3
-- What the Interact remote takes.
const LONGEST_ID = 32
-- Who says that a player carries something, and why they are slower then
const HANDS = "Hands"

type Person = {
	-- What each system says the player is doing, by the system's name.
	States: { [string]: StateRules.State? },
	SlowDowns: { [string]: SpeedRules.SlowDown? },
}

const uses: { [string]: UseSharedService.Use? } = {}
-- Hears when the thing of a use is destroyed, by the use's id.
const endings: { [string]: RBXScriptConnection? } = {}
const people: { [Player]: Person? } = {}

local function personOf(player: Player): Person
	local current = people[player]
	if current then
		return current
	end
	local new: Person = { States = {}, SlowDowns = {} }
	people[player] = new
	return new
end

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function stateOf(player: Player): StateRules.State
	local humanoid = humanoidOf(player)
	if humanoid == nil or humanoid.Health <= 0 then
		return "Down"
	end
	local person = people[player]
	local state: StateRules.State = if person
		then StateRules.strongest(person.States)
		else "Walking"
	return if humanoid.Sit then StateRules.stronger(state, "Sitting") else state
end

local function setState(player: Player, who: string, state: StateRules.State?)
	if state or people[player] then
		personOf(player).States[who] = state
	end
end

local function setSlowDown(player: Player, reason: string, slowDown: SpeedRules.SlowDown?)
	if slowDown == nil and people[player] == nil then
		return
	end
	local person = personOf(player)
	if slowDown == nil and person.SlowDowns[reason] == nil then
		return
	end
	person.SlowDowns[reason] = slowDown
	local total = SpeedRules.join(person.SlowDowns)
	player:SetAttribute(PLAYER.Factor, total.Factor)
	player:SetAttribute(PLAYER.NoRun, total.NoRun)
	player:SetAttribute(PLAYER.NoJump, total.NoJump)
end

local function forget(id: string)
	uses[id] = nil
	local ending = endings[id]
	if ending then
		ending:Disconnect()
		endings[id] = nil
	end
end

--[[
	Puts a use on the list of everybody who comes near it. It goes away with
	Remove, or with the part it is at.
]]
function Module:Add(use: UseSharedService.Use)
	local id, at = use.Id, use.At
	local old = uses[id]
	-- A thing that was destroyed has no parent. Its use goes a moment later, and
	-- a farm can be built again before that.
	if old and old.At.Parent then
		error(`[Use] there is already a use called {id}`, 2)
	elseif (utf8.len(id) or math.huge) > LONGEST_ID then
		error(`[Use] {id} has more than {LONGEST_ID} letters`, 2)
	elseif CollectionService:HasTag(at, UseSharedService.Tag) then
		error(`[Use] {at:GetFullName()} already has a use`, 2)
	elseif use.StandsOn and not at:IsDescendantOf(use.StandsOn) then
		error(`[Use] {id} is not in the block that it stands on`, 2)
	end
	forget(id)
	uses[id] = use
	at:SetAttribute(USE.Id, id)
	at:SetAttribute(USE.Text, use.Text)
	at:SetAttribute(USE.Note, use.Note)
	at:SetAttribute(USE.Reach, use.Reach)
	at:SetAttribute(USE.StandsOn, if use.StandsOn then use.StandsOn.Name else nil)
	at:SetAttribute(USE.WithFullHands, use.WithFullHands)
	at:SetAttribute(USE.Hold, use.Hold)
	at:SetAttribute(USE.Weight, use.Weight)
	endings[id] = at.Destroying:Once(function()
		forget(id)
	end)
	-- The tag comes last, so a device that hears of it can read the rest.
	CollectionService:AddTag(at, UseSharedService.Tag)
end

--[[
	Changes what the button says, such as from "Open" to "Close". Something that
	is not the same thing any more, such as the next thing for sale, needs a new
	id instead: a press that is on its way still means the old one.
]]
function Module:SetText(id: string, text: string, note: string?)
	local use = uses[id]
	if use then
		use.At:SetAttribute(USE.Text, text)
		use.At:SetAttribute(USE.Note, note)
	end
end

--[[
	Takes a use off the list. It does nothing when there is none.
]]
function Module:Remove(id: string)
	local use = uses[id]
	if use then
		forget(id)
		CollectionService:RemoveTag(use.At, UseSharedService.Tag)
	end
end

--[[
	What this player is doing. A dead one, or one without a body, is down.
]]
function Module:GetState(player: Player): StateRules.State
	return stateOf(player)
end

--[[
	Says what a player is doing, until the same who says something else, or nil
	when it is over. The strongest state of all systems counts. Sitting and Down
	need no word: the server sees them.
]]
function Module:SetState(player: Player, who: string, state: StateRules.State?)
	setState(player, who, state)
end

--[[
	Makes a player slower for this reason, until it is called with the same
	reason and nil. Several reasons multiply.

		UseServerService:SlowDown(player, "Hunger", { Factor = 0.85 })
]]
function Module:SlowDown(player: Player, reason: string, slowDown: SpeedRules.SlowDown?)
	local factor = if slowDown then slowDown.Factor else nil
	if factor and not (factor > 0 and factor <= 1) then
		error(`[Use] {reason} can't leave {factor} of a player's speed`, 2)
	end
	setSlowDown(player, reason, slowDown)
end

--[[
	Says how heavy the thing in a player's hands is, in kg, or nil once their
	hands are empty. With a heavy one they walk slower and can't run or jump.
]]
function Module:SetHands(player: Player, weight: number?)
	if weight then
		setState(player, HANDS, "Carrying")
		setSlowDown(player, HANDS, SpeedRules.slowDownOf(UseSharedService:GetSpeeds(), weight))
	else
		setState(player, HANDS, nil)
		setSlowDown(player, HANDS, nil)
	end
end

--[[
	Does what a player's button said, if they really can.
]]
function Module:Interact(player: Player, id: string)
	local use = uses[id]
	if use == nil or not StateRules.allows(stateOf(player), use.WithFullHands == true) then
		return
	end
	local humanoid = humanoidOf(player)
	local body = if humanoid then humanoid.RootPart else nil
	if body == nil or not use.At:IsDescendantOf(workspace) then
		return
	end
	local reach = (use.Reach or UseSharedService.Reach) + SLACK
	if
		UseSharedService.isInReach(UseSharedService.reachedAt(use.At), body.Position, reach)
		and Permissions:May(player, "Use", use.FarmId)
	then
		use.OnUse(player)
	end
end

--[[
	Forgets a player who left.
]]
function Module:RemovePlayer(player: Player)
	people[player] = nil
end

function Module:Init()
	takeOverPrompts()
	NetServerService:On("Interact", function(player: Player, id: string)
		self:Interact(player, id)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		self:RemovePlayer(player)
	end)
end

function Module:Start()
	-- A new body starts at this speed. After that the player's own device sets
	-- it, because Roblox moves the body there.
	StarterPlayer.CharacterWalkSpeed = UseSharedService:GetSpeeds().Walk
end

return Module
