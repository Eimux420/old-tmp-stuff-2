--!strict

--[[
	The shape of a save, and what the save system asks of a store. Two things
	fit behind Store: the fake cloud, and Roblox's data stores (RobloxStore).
]]

const Types = require("@game/ServerScriptService/Modules/Shared/Types")

export type Farm = {
	parts: { Types.PartRecord },
	vehicles: { Types.VehicleRecord },
}

-- What one player's key holds. The keys are stored, so a change to any of
-- them needs a new schema (Implementation/SaveSchema).
export type Save = {
	schema: number,
	cash: number,
	farms: {
		main: Farm,
		hardcore: Farm?,
	},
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
	-- The save of a new player. A new table every time.
	Blank: () -> Save,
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
