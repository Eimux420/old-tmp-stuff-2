--!strict

--[[
	The shapes a farm's save holds (file 04, section 6). Short keys keep a save
	small, so each key is named in its comment.

	Players have saves of these shapes. So no key goes away or gets another meaning
	without a new schema (SaveSystem/Implementation/SaveSchema).
]]

-- One real part in one farm's save.
export type PartRecord = {
	u: string, -- its id, from SaveServerService:NewId, such as "4ldqpds.2z"
	t: string, -- part type id from Data/Parts, such as "carb_single"
	-- Where it is, such as "car:4ldqpds.1:carb". Shared/Places has every place
	-- there is.
	at: string,
	-- Bolts, one digit each from 0 (loose) to 8 (tight), such as "8880".
	b: string?,
	c: number, -- condition from 0 to 100, with up to 2 decimals
	-- Quality: 0 used, 1 new (the default, not saved), 2 racing.
	q: number?,
	-- Extra values from Data/PartValues, such as { oil = 3.2 }.
	x: { [string]: number }?,
	-- Where it lies, only when at is "world" or "ground" (Shared/Places): X, Y and Z
	-- in studs. A fourth number may say how far it is turned around Y, in degrees.
	p: { number }?,
}

-- One vehicle in one farm's save.
export type VehicleRecord = {
	v: string, -- its id, such as "4ldqpds.1"
	k: string, -- kind: "kettu", "van", "tuisku" or "kicksled"
	-- The vehicle's own values from Data/PartValues, such as odo.
	x: { [string]: number },
}

return {}
