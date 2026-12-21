--!strict

--[[
	The shapes a farm's save holds (file 04, section 6). Short keys keep a save
	small, so each key is named in its comment.
]]

-- One real part in one farm's save.
export type PartRecord = {
	u: string, -- unique id on this farm, such as "k3f"
	t: string, -- part type id from Data/Parts, such as "carb_single"
	at: string, -- where it is: "car:v1:carb", "stand:s1:carb", "box:c4", "bp:12345", "lost" or "world"
	b: string?, -- bolts, one digit each from 0 (loose) to 8 (tight), such as "8880"
	c: number, -- condition from 0 to 100, with up to 2 decimals
	q: number?, -- quality: 0 used, 1 new (the default, not saved), 2 racing
	x: { [string]: number }?, -- extra values from Data/PartValues, such as { oil = 3.2 }
	p: { number }?, -- position relative to its building, only when at is "world"
}

-- One vehicle in one farm's save.
export type VehicleRecord = {
	v: string, -- vehicle id on this farm, such as "v1"
	k: string, -- kind: "kettu", "van", "tuisku" or "kicksled"
	x: { [string]: number }, -- the vehicle's own values from Data/PartValues, such as odo
}

return {}
