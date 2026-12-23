--!strict

const DoorLeaf = require("./DoorLeaf")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const CHECKS_A_SECOND = 5
const SHUT_AFTER = 10
-- A press so soon after the door moved comes from somebody who saw it as it was
-- before, such as a second player who wanted to open it too.
const SETTLE = 0.5

--[[
	Every door that players can open. It opens away from whoever uses it, and
	shuts when somebody shuts it, or by itself. It never shuts on anybody: it
	waits until its doorway is free.

	The server turns a leaf at once. Each player's device lets its own copy swing
	there (DoorClientService).
]]
local Module = {}

export type Door = {
	-- At most 30 letters, and the only door with this id.
	Id: string,
	-- One, or the two of a gate. Each has an attachment called Hinge at the edge
	-- it turns on.
	Leaves: { BasePart },
	-- The farm it belongs to, for Permissions.
	FarmId: string?,
	-- Seconds until it shuts by itself once nobody is in the doorway. 10 unless
	-- it says so.
	ShutAfter: number?,
}

-- Tells which door opened (true) or shut (false), and who did it. Nobody did
-- when it shut by itself.
Module.Moved = Signal.new() :: Signal.Signal<string, boolean, Player?>

type Hung = {
	Door: Door,
	IsOpen: boolean,
	-- Who wants it shut as soon as its doorway is free
	Closer: Player?,
	-- Seconds since it moved, and since somebody was in its doorway
	Since: number,
	FreeFor: number,
}

const doors: { [string]: Hung? } = {}

-- The id of the use on one of its leaves
local function useOf(door: Door, number: number): string
	return if number == 1 then door.Id else `{door.Id}/{number}`
end

local function isBlocked(hung: Hung): boolean
	for _, leaf in hung.Door.Leaves do
		if DoorLeaf.isBlocked(leaf) then
			return true
		end
	end
	return false
end

-- Opens a door away from somebody at from, or shuts it when from is nil.
local function move(hung: Hung, from: Vector3?, player: Player?)
	local door = hung.Door
	hung.IsOpen = from ~= nil
	hung.Closer = nil
	hung.Since = 0
	hung.FreeFor = 0
	for number, leaf in door.Leaves do
		local goal = if from then DoorLeaf.awayFrom(leaf, from) else 0
		DoorLeaf.turn(leaf, goal)
		-- An open leaf is air, so nobody is caught between it and a wall.
		leaf.CanCollide = not hung.IsOpen
		leaf:SetAttribute(DoorLeaf.GoalAttribute, goal)
		UseServerService:SetText(useOf(door, number), if hung.IsOpen then "Close" else "Open")
	end
	Module.Moved:Fire(door.Id, hung.IsOpen, player)
end

local function use(hung: Hung, player: Player)
	local character = player.Character
	if hung.Since < SETTLE or character == nil then
		return
	end
	if not hung.IsOpen then
		move(hung, character:GetPivot().Position, player)
	elseif isBlocked(hung) then
		hung.Closer = player
	else
		move(hung, nil, player)
	end
end

local function isGone(door: Door): boolean
	return door.Leaves[1].Parent == nil
end

--[[
	Hangs a door that is shut now, with a button on each of its leaves. It goes
	away with its first leaf.
]]
function Module:Add(door: Door)
	local id = door.Id
	local old = doors[id]
	if old and not isGone(old.Door) then
		error(`[Door] there is already a door called {id}`, 2)
	end
	local hung: Hung = {
		Door = door,
		IsOpen = false,
		Closer = nil,
		Since = SETTLE,
		FreeFor = 0,
	}
	doors[id] = hung
	for number, leaf in door.Leaves do
		DoorLeaf.hang(leaf)
		UseServerService:Add({
			Id = useOf(door, number),
			At = leaf,
			Text = "Open",
			WithFullHands = true,
			FarmId = door.FarmId,
			OnUse = function(player: Player)
				use(hung, player)
			end,
		})
	end
end

--[[
	Whether a door is open. A door that is not there is not open.
]]
function Module:IsOpen(id: string): boolean
	local hung = doors[id]
	return hung ~= nil and hung.IsOpen and not isGone(hung.Door)
end

--[[
	Shuts what should shut by now. dt is in seconds.
]]
function Module:Update(dt: number)
	for id, hung in doors :: { [string]: Hung } do
		if isGone(hung.Door) then
			doors[id] = nil
			continue
		end
		hung.Since += dt
		if not hung.IsOpen then
			continue
		elseif isBlocked(hung) then
			hung.FreeFor = 0
			continue
		end
		hung.FreeFor += dt
		if hung.Closer or hung.FreeFor >= (hung.Door.ShutAfter or SHUT_AFTER) then
			move(hung, nil, hung.Closer)
		end
	end
end

function Module:Start()
	SchedulerSharedService:Every("Doors", CHECKS_A_SECOND, function(dt: number)
		self:Update(dt)
	end)
end

return Module
