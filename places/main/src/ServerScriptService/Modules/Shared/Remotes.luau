--!strict

--[[
	Every remote in the game (file 04, section 3.5). NetServerService makes one
	RemoteEvent, or UnreliableRemoteEvent, per entry, and Net checks every
	message from a client against its entry before any system sees it. A new
	remote is one new entry here.

	Net checks only the kind and size of each argument. The system that owns a
	remote checks the rest: whether the slot exists, the price, the distance.
]]

export type Kind = "string" | "number" | "boolean" | "Vector3"

export type Arg = {
	Name: string,
	-- One kind, or several where the argument may be any of them.
	Kinds: { Kind },
	-- Whether a client may leave it out (send nil).
	Optional: boolean,
	-- Strings: the most bytes.
	MaxLength: number?,
	-- Numbers: whole numbers only, and the smallest and largest allowed.
	Whole: boolean?,
	Min: number?,
	Max: number?,
}

export type Remote = {
	Name: string,
	-- True for a client's request to the server, false for the server's news to clients.
	FromClient: boolean,
	-- Unreliable remotes may drop or reorder messages, for data that is soon out of date.
	Unreliable: boolean,
	-- Client remotes: the calls a second each player may make.
	PerSecond: number?,
	-- Client remotes: exactly these arguments, in this order.
	Args: { Arg },
}

-- Longest strings, in bytes.
const UID = 12 -- part, item and vehicle uids
const SLOT_ID = 24
const ID = 32 -- other ids: targets, containers, shops, items, buyers, jobs, commands
const WORD = 16 -- actions, modes, controls, kinds, fields, line ids and setting values
const KEY = 24 -- setting keys
const TEXT = 32 -- text a player types, such as a licence plate
const DEV_ARGS = 200

local function text(name: string, maxLength: number, optional: boolean?): Arg
	return { Name = name, Kinds = { "string" }, Optional = optional == true, MaxLength = maxLength }
end

local function number(name: string): Arg
	return { Name = name, Kinds = { "number" }, Optional = false }
end

local function whole(name: string, min: number, max: number?, optional: boolean?): Arg
	return {
		Name = name,
		Kinds = { "number" },
		Optional = optional == true,
		Whole = true,
		Min = min,
		Max = max,
	}
end

local function flag(name: string, optional: boolean?): Arg
	return { Name = name, Kinds = { "boolean" }, Optional = optional == true }
end

local function position(name: string): Arg
	return { Name = name, Kinds = { "Vector3" }, Optional = false }
end

local function client(name: string, perSecond: number, args: { Arg }, unreliable: boolean?): Remote
	return {
		Name = name,
		FromClient = true,
		Unreliable = unreliable == true,
		PerSecond = perSecond,
		Args = args,
	}
end

local function server(name: string, unreliable: boolean?): Remote
	return { Name = name, FromClient = false, Unreliable = unreliable == true, Args = {} }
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
	client("CarControl", 20, { text("vehicleUid", UID), text("control", WORD), number("value") }),
	client("CarReport", 15, {
		text("vehicleUid", UID),
		number("rpm"),
		number("throttle"),
		whole("gear", -1, 8),
	}, true),
	client("Unstuck", 1 / 60, { text("vehicleUid", UID) }),
	client("Tow", 1 / 10, { text("vehicleUid", UID) }),
	client("Buy", 3, { text("shop", ID), text("item", ID), whole("qty", 1, 10) }),
	client("Order", 3, { text("shop", ID), text("item", ID), whole("qty", 1, 10) }),
	client("Sell", 3, { text("buyer", ID), text("item", ID), whole("qty", 1, 10) }),
	client("Use", 3, { text("itemUid", UID) }),
	client("Job", 5, { text("jobId", ID), text("action", WORD) }),
	client("Revive", 5, { whole("targetUserId", 1), flag("holding") }),
	client("Crew", 2, {
		text("action", WORD),
		whole("targetUserId", 1, nil, true),
		flag("flag", true),
	}),
	client("Ping", 2, { text("kind", WORD), position("position") }),
	client("QuickChat", 2, { text("lineId", WORD), position("position") }),
	client("SetText", 1 / 10, { text("field", WORD), text("text", TEXT) }),
	client("Settings", 5, {
		text("key", KEY),
		{
			Name = "value",
			Kinds = { "boolean", "number", "string" },
			Optional = false,
			MaxLength = WORD,
		},
	}),
	client("RoadCheck", 1 / 2, { text("vehicleUid", UID), text("action", WORD) }),
	client("Race", 1 / 2, { text("vehicleUid", UID), text("action", WORD) }),
	client("Dev", 5, { text("command", ID), text("args", DEV_ARGS, true) }),
	server("Snapshot"),
	server("Delta"),
	server("Notify"),
	server("Fx", true),
}

const ByName: { [string]: Remote } = {}
for _, remote in List do
	ByName[remote.Name] = remote
end

return {
	List = List,
	ByName = ByName,
}
