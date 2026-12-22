--!strict

-- Seconds. The picture is slow while the average of this long is below this
-- many frames a second.
const WINDOW = 3
const SMOOTH = 30

export type Measured = {
	-- Seconds
	Longest: number,
	-- Seconds after the fade until the picture was slow for the last time. As
	-- long as the whole measurement if it stayed slow.
	SmoothAfter: number,
}

--[[
	How smooth the picture was from the start of a fade on (file 06, section
	13.2, line 7). The frames are their lengths in seconds, one after another.
]]
local function measureFrames(frames: { number }, fade: number): Measured
	local longest, now, slowUntil = 0, 0, 0
	local first, inWindow = 1, 0
	for index, length in frames do
		longest = math.max(longest, length)
		now += length
		inWindow += length
		while inWindow - frames[first] >= WINDOW do
			inWindow -= frames[first]
			first += 1
		end
		if inWindow >= WINDOW and (index - first + 1) / inWindow < SMOOTH then
			slowUntil = now
		end
	end
	return { Longest = longest, SmoothAfter = math.max(slowUntil - fade, 0) }
end

return measureFrames
