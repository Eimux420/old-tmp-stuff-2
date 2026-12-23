--!strict

--[[
	How the words of a warning are written: what is wrong with the marker pen, and
	what follows in small below it.
]]
local Module = {}

export type Written = {
	Main: string,
	-- What stands below it, or nil
	Rest: string?,
	-- Whether the marker pen writes the first line. Its letters are hard to read in
	-- a long one.
	IsMarker: boolean,
}

const LONGEST_MARKER = 36

--[[
	Takes a warning's words apart after the first sentence.
]]
function Module.write(words: string): Written
	local first, rest = string.match(words, "^(.-[%.!%?])%s+(%S.*)$")
	local main = first or words
	-- A full stop at the end of a strip of tape looks like a dirty spot.
	main = string.gsub(main, "%.$", "")
	return { Main = main, Rest = rest, IsMarker = #main <= LONGEST_MARKER }
end

return Module
