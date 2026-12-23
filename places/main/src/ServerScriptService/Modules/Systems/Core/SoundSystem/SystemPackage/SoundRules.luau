--!strict

--[[
	Which sounds play when more want to than a device may play at once, and how
	loud one is from afar.
]]
local Module = {}

-- A piece of a recording from the Creator Store.
export type Clip = {
	Asset: string,
	From: number, -- seconds into the recording
	To: number,
	Volume: number,
	Speed: number,
}

export type Sound = {
	-- Played in turn, so that no two in a row are the same
	Clips: { Clip },
	-- The higher, the more important. A less important one makes room.
	Rank: number,
	-- How many of it play at once
	AtOnce: number,
	-- Studs from where it is silent. A sound without it has no place in the
	-- world, and is always as loud.
	Far: number?,
}

-- One that plays now, or wants to
export type Voice = { Id: string, Rank: number, Loudness: number, Started: number }

-- Full this near, in studs
const NEAR = 5
-- How much is left at this share of the way
const MIDDLE, LEFT = 0.35, 0.35

--[[
	The loudness, from 0 to 1, by the studs to a sound that is silent from far on.
]]
function Module.curve(far: number): { [number]: number }
	return { [0] = 1, [NEAR] = 1, [NEAR + (far - NEAR) * MIDDLE] = LEFT, [far] = 0 }
end

function Module.loudnessAt(far: number, distance: number): number
	local share = math.clamp((distance - NEAR) / (far - NEAR), 0, 1)
	return if share < MIDDLE
		then 1 - (1 - LEFT) * share / MIDDLE
		else LEFT * (1 - (share - MIDDLE) / (1 - MIDDLE))
end

-- Whether a has to go before b does.
local function isWeaker(a: Voice, b: Voice): boolean
	if a.Rank ~= b.Rank then
		return a.Rank < b.Rank
	elseif a.Loudness ~= b.Loudness then
		return a.Loudness < b.Loudness
	end
	return a.Started < b.Started
end

local function weakest(voices: { Voice }, id: string?): number?
	local found: number? = nil
	for index, voice in voices do
		if (id == nil or voice.Id == id) and (found == nil or isWeaker(voice, voices[found])) then
			found = index
		end
	end
	return found
end

--[[
	Whether a new sound may play beside these, and the number of the one that
	stops for it, if one has to. At most atOnce of its own kind play, and at most
	limit of all.
]]
function Module.makeRoom(
	voices: { Voice },
	new: Voice,
	atOnce: number,
	limit: number
): (boolean, number?)
	if new.Loudness <= 0 then
		return false, nil
	end
	local same = 0
	for _, voice in voices do
		if voice.Id == new.Id then
			same += 1
		end
	end
	if same < atOnce and #voices < limit then
		return true, nil
	end
	local index = weakest(voices, if same >= atOnce then new.Id else nil)
	if index == nil or isWeaker(new, voices[index]) then
		return false, nil
	end
	return true, index
end

return Module
