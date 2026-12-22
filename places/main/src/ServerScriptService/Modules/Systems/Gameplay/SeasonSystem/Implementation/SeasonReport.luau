--!strict

--[[
	What a player's device tells the season test's server:

	Shown: the picture came back after a turn. Id is the turn, First the seconds
	it was late, Second how much of the other season is left here, and Text the
	checks that were wrong.
	Arrived: a player who joined sees the map. Id is the turn, and Text the
	checks that were wrong.
	Wheels: what the wheels felt on a ride. Id is the ride, and Text the names
	of the surfaces.
	Frames: how smooth a turn was. Id is the turn, First the longest frame in
	seconds, Second the seconds after the fade until 30 frames a second, and
	Text the frames a second just before the fade.
	Memory: Id is the turn, and First the megabytes 20 seconds after it.
	Error: Id is how many red errors there were so far, and Text the last one.
]]
export type Kind = "Shown" | "Arrived" | "Wheels" | "Frames" | "Memory" | "Error"

export type Report = {
	Kind: Kind,
	Id: number,
	First: number,
	Second: number,
	Text: string,
}

const KINDS: { [string]: Kind } = {
	Shown = "Shown",
	Arrived = "Arrived",
	Wheels = "Wheels",
	Frames = "Frames",
	Memory = "Memory",
	Error = "Error",
}
-- The Dev remote carries 200 characters.
const MOST_TEXT = 140
const LARGEST = 1e6
-- Between two names in a text. The name of a surface can have a comma.
const BETWEEN = "; "

local Module = {}

-- Writes a report as one line for the Dev remote.
function Module.write(report: Report): string
	return string.format(
		"%s|%d|%.3f|%.3f|%s",
		report.Kind,
		report.Id,
		report.First,
		report.Second,
		string.sub(report.Text, 1, MOST_TEXT)
	)
end

-- Writes names as one text, in the order of the alphabet.
function Module.join(names: { string }): string
	local sorted = table.clone(names)
	table.sort(sorted)
	return table.concat(sorted, BETWEEN)
end

-- The names in a text that join wrote.
function Module.split(text: string): { string }
	return if text == "" then {} else string.split(text, BETWEEN)
end

local function toNumber(text: string): number?
	local number = tonumber(text)
	return if number and math.abs(number) <= LARGEST then number else nil
end

-- Reads a line that came from a player's device, or answers nil for one that
-- is no report.
function Module.read(line: string): Report?
	local kindName, id, first, second, text =
		string.match(line, "^(%a+)|([^|]+)|([^|]+)|([^|]+)|(.*)$")
	if not (kindName and id and first and second and text) then
		return nil
	end
	local kind: Kind? = KINDS[kindName]
	local idNumber, firstNumber, secondNumber = toNumber(id), toNumber(first), toNumber(second)
	if not (kind and idNumber and firstNumber and secondNumber) then
		return nil
	end
	return {
		Kind = kind,
		Id = idNumber,
		First = firstNumber,
		Second = secondNumber,
		Text = string.sub(text, 1, MOST_TEXT),
	}
end

return Module
