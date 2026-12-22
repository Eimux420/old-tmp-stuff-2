--!strict

const NetTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetTypes")

--[[
	Every remote in the game (file 04, section 3.5). Net makes one
	RemoteEvent, or UnreliableRemoteEvent, per entry, and checks every message
	from a client against its entry before any system sees it. A new remote is
	one new entry here.

	Net checks only the kind and size of each argument. The system that owns a
	remote checks the rest: whether the slot exists, the price, the distance.
]]

type Arg = NetTypes.Arg
type Remote = NetTypes.Remote

-- The most characters in each kind of text. Part, item and vehicle uids, which
-- Shared/ThingId makes:
const UID = 16
const SLOT_ID = 24
-- Other ids: targets, containers, shops, items, buyers, jobs, commands and
-- quick chat lines.
const ID = 32
-- Actions, modes, controls, kinds, fields and setting values.
const WORD = 16
-- Setting keys.
const KEY = 24
-- Text a player types, such as a licence plate.
const TEXT = 32
const DEV_ARGS = 200

-- The largest whole number a Luau number holds exactly. Every user id fits.
const MOST_USER_ID = 2 ^ 53 - 1
-- Engine speed for sound, well above the Kettu's highest rev limit, 6,600 rpm
-- (file 01).
const MOST_RPM = 10000

local function text(name: string, maxLength: number): Arg
	return { Name = name, Kinds = { "string" }, IsOptional = false, MaxLength = maxLength }
end

local function number(name: string, min: number, max: number): Arg
	return { Name = name, Kinds = { "number" }, IsOptional = false, Min = min, Max = max }
end

local function whole(name: string, min: number, max: number): Arg
	return {
		Name = name,
		Kinds = { "number" },
		IsOptional = false,
		IsWhole = true,
		Min = min,
		Max = max,
	}
end

local function flag(name: string): Arg
	return { Name = name, Kinds = { "boolean" }, IsOptional = false }
end

local function position(name: string): Arg
	return { Name = name, Kinds = { "Vector3" }, IsOptional = false }
end

-- Lets a client leave the argument out.
local function optional(arg: Arg): Arg
	arg.IsOptional = true
	return arg
end

-- A client remote. A player may make twice its limit at once, and at least
-- one call.
local function client(name: string, perSecond: number, args: { Arg }): Remote
	return {
		Name = name,
		IsFromClient = true,
		IsUnreliable = false,
		PerSecond = perSecond,
		Burst = math.max(2 * perSecond, 1),
		Args = args,
	}
end

local function server(name: string): Remote
	return { Name = name, IsFromClient = false, IsUnreliable = false, Args = {} }
end

-- Lets Roblox drop or reorder the remote's messages, for data that is soon
-- out of date.
local function unreliable(remote: Remote): Remote
	remote.IsUnreliable = true
	return remote
end

const List: { Remote } = {
	client("Interact", 5, { text("targetId", ID) }),
	client("PickUp", 4, { text("itemUid", UID) }),
	client("Drop", 4, { flag("throw") }),
	client("Store", 4, { text("itemUid", UID), text("containerId", ID) }),
	client("Take", 4, { text("itemUid", UID), text("containerId", ID) }),
	client("FitPart", 2, { text("partUid", UID), text("slotId", SLOT_ID) }),
	client("RemovePart", 2, { text("vehicleUid", UID), text("slotId", SLOT_ID) }),
	client("Bolt", 10, {
		text("vehicleUid", UID),
		text("slotId", SLOT_ID),
		whole("bolt", 1, 16),
		text("mode", WORD),
	}),
	client("CarControl", 20, {
		text("vehicleUid", UID),
		text("control", WORD),
		-- Each control has its own range, which the car system checks.
		number("value", -math.huge, math.huge),
	}),
	unreliable(client("CarReport", 15, {
		text("vehicleUid", UID),
		number("rpm", 0, MOST_RPM),
		number("throttle", 0, 1),
		whole("gear", -1, 8),
	})),
	client("Unstuck", 1 / 60, { text("vehicleUid", UID) }),
	client("Tow", 1 / 10, { text("vehicleUid", UID) }),
	client("Buy", 3, { text("shop", ID), text("item", ID), whole("qty", 1, 10) }),
	client("Order", 3, { text("shop", ID), text("item", ID), whole("qty", 1, 10) }),
	client("Sell", 3, { text("buyer", ID), text("item", ID), whole("qty", 1, 10) }),
	client("Use", 3, { text("itemUid", UID) }),
	client("Job", 5, { text("jobId", ID), text("action", WORD) }),
	client("Revive", 5, { whole("targetUserId", 1, MOST_USER_ID), flag("holding") }),
	client("Crew", 2, {
		text("action", WORD),
		optional(whole("targetUserId", 1, MOST_USER_ID)),
		optional(flag("flag")),
	}),
	client("Ping", 2, { text("kind", WORD), position("position") }),
	client("QuickChat", 2, { text("lineId", ID), position("position") }),
	client("SetText", 1 / 10, { text("field", WORD), text("text", TEXT) }),
	client("Settings", 5, {
		text("key", KEY),
		{
			Name = "value",
			Kinds = { "boolean", "number", "string" },
			IsOptional = false,
			MaxLength = WORD,
		},
	}),
	client("RoadCheck", 1 / 2, { text("vehicleUid", UID), text("action", WORD) }),
	client("Race", 1 / 2, { text("vehicleUid", UID), text("action", WORD) }),
	client("Dev", 5, { text("command", ID), optional(text("args", DEV_ARGS)) }),
	server("Snapshot"),
	server("Delta"),
	server("Notify"),
	unreliable(server("Fx")),
}

return {
	List = List,
}
