--!strict

-- Seconds. The picture is smooth when the average of this long is at least
-- this many frames a second.
const WINDOW = 3
const SMOOTH = 30

export type Measured = {
	-- Seconds
	Longest: number,
	-- Seconds after the fade until the picture was smooth again. As long as
	-- the whole measurement if it never was.
	SmoothAfter: number,
}

--[[
	How smooth the picture was from the start of a fade on (file 06, section
	13.2, line 7). The frames are their lengths in seconds, one after another.
]]
local function measureFrames(frames: { number }, fade: number): Measured
	local longest, now = 0, 0
	local smoothAt: number? = nil
	local first, inWindow = 1, 0
	for index, length in frames do
		longest = math.max(longest, length)
		now += length
		inWindow += length
		while inWindow - frames[first] >= WINDOW do
			inWindow -= frames[first]
			first += 1
		end
		local isFull = inWindow >= WINDOW
		local rate = (index - first + 1) / inWindow
		if not smoothAt and isFull and now >= fade and rate >= SMOOTH then
			smoothAt = now
		end
	end
	return { Longest = longest, SmoothAfter = math.max((smoothAt or now) - fade, 0) }
end

return measureFrames
