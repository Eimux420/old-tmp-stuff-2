--!strict

--[[
	The shape of a save, what a system says about its drawer in it, and what
	the save system asks of a store. Two things fit behind Store: the fake
	cloud, and Roblox's data stores (RobloxStore).
]]

const Types = require("@game/ServerScriptService/Modules/Shared/Types")

-- What the game remembers about a player. It has one drawer for each system,
-- by the drawer's name, such as money. A system reads and changes only its
-- own, through SaveServerService.
export type PlayerRecord = { [string]: any }

-- The same for a farm. These two drawers are written out because several
-- systems work with them.
export type FarmRecord = {
	parts: { Types.PartRecord },
	vehicles: { Types.VehicleRecord },
	[string]: any,
}

-- What one player's key holds. The keys are stored, so a change to any of
-- them needs a new schema (Implementation/SaveSchema).
export type Save = {
	schema: number,
	player: PlayerRecord,
	farms: {
		main: FarmRecord,
		hardcore: FarmRecord?,
	},
}

--[[
	What a system says about its drawer. It is a file of its own in the
	system's folder, whose name ends in "Drawer", and the system hands it to
	SaveServerService:AddDrawer in its Init.

	The contents are plain data: text, finite numbers, true and false, lists,
	and tables with text as keys. None of the functions may wait.
]]
export type Drawer<T> = {
	-- Whose record it is in.
	Record: "Player" | "Farm",
	-- Its key in the record, a short word. No two drawers of a record share
	-- one, and it stays once players have saves.
	Name: string,
	-- What a new player or a new farm has in it. A new table every time.
	Blank: () -> T,
	-- What is wrong with the contents, or nil. With a mistake, nothing of the
	-- whole save is written, and the last good one stays.
	Problem: (contents: T) -> string?,
	-- Gives what is stored: smaller, or the same. It gets a copy, so it may
	-- change it.
	Shorten: ((contents: T) -> T)?,
	-- Puts right what a loaded save has wrong. Gives the contents, and a line
	-- for the log about each change.
	Mend: ((contents: T) -> (T, { string }))?,
	-- Every save there ever was has this drawer, so one without it is broken
	-- and does not open. Without this, a save that lacks the drawer is from
	-- before its system existed, and gets a blank one.
	IsAlwaysThere: boolean?,
}

-- A save as a store hands it over: it can come from any schema, and nobody
-- has checked it yet. A new player's is empty.
export type RawSave = { [string]: any }

-- What a schema is made of.
export type Schema = {
	-- The schema this server writes, and the newest one it can read.
	Current: number,
	-- Steps[n] turns a save of schema n into one of schema n + 1.
	Steps: { [number]: (save: RawSave) -> () },
	Drawers: { Drawer<any> },
	-- The drawers without which no save may open here, such as "Farm.parts". One
	-- of them is missing when its system failed to load.
	MustHave: { string }?,
}

-- What a store calls on the one who claimed a save.
export type Holder = {
	-- Whether somebody still waits for the claim. The store asks before every
	-- try, and gives up once nobody does.
	IsWanted: () -> boolean,
	-- Gives what to write. The store calls it just before every write, also
	-- before the ones it starts by itself, so it never waits. With nil, the
	-- store keeps what it has.
	Pack: () -> RawSave?,
	-- The store has ended the session by itself: another server has taken the
	-- save over, or this one is closing.
	Lost: () -> (),
	-- The session has ended, and its last write is through.
	Over: () -> (),
	-- A write is through.
	Written: (() -> ())?,
	-- The store could not write. It only tries again by itself for the last write
	-- of a session.
	Failed: (() -> ())?,
}

-- One server's hold on one save. No other server can write it meanwhile.
export type Session = {
	-- Writes once. When that fails, the next write makes up for it.
	Write: () -> (),
	-- Ends the session: writes a last time, again and again until it is
	-- through, and lets go of the save.
	Release: () -> (),
}

export type Store = {
	-- Begins a session, and gives what is stored with it. It waits for the
	-- store, and gives nil when it gave up.
	Claim: (key: string, holder: Holder) -> (Session?, RawSave?),
	-- Puts a save of an older schema away, under the same key in a place of its
	-- own, where it replaces the one before. It waits for the store, and says
	-- whether the copy is there.
	KeepOriginal: (key: string, original: RawSave) -> boolean,
}

return {}
