--!strict

--[[
	Which of the things in reach a player means.
]]
local Module = {}

-- How much looking a quarter turn away from a thing counts against it, in
-- studs. It grows evenly with the angle, so also in an engine bay, where parts
-- are half a stud apart, the one in the middle of the screen wins.
const LOOK_WEIGHT = 30
const QUARTER_TURN = math.pi / 2
-- How much better another thing has to be than the one the button is on, in
-- studs. Without it the button jumps between two that are as good.
const STAY = 1
-- A view from farther than this, in studs, is one from behind the player.
const BEHIND = 4
const FLAT = Vector3.new(1, 0, 1)
-- What is shorter than this has no direction.
const NO_WAY = 0.1
-- How far to the side something can be that a player still faces.
const FACED = math.rad(60)

export type Choice = {
	Key: string, -- stays the same while it is about the same thing
	At: Vector3,
	-- Studs that count against it, for one the player means less often.
	Weight: number?,
	-- Whatever is the same for things that belong together, such as the seats of
	-- one car. Only the nearest of them can win.
	Group: unknown,
}

--[[
	How far something is from a player whose body is at from, as if things they
	do not look at were farther away. view is where their camera is.
]]
function Module.weigh(at: Vector3, from: Vector3, view: CFrame): number
	local way, look = at - view.Position, view.LookVector
	if (view.Position - from).Magnitude > BEHIND then
		-- The camera looks down at the body, and the player along the ground.
		way = (at - from) * FLAT
		look *= FLAT
	end
	local distance = (at - from).Magnitude
	if way.Magnitude < NO_WAY or look.Magnitude < NO_WAY then
		return distance
	end
	return distance + way:Angle(look) / QUARTER_TURN * LOOK_WEIGHT
end

-- What counts against a choice wherever the player looks.
local function handicapOf(choice: Choice, present: string?): number
	return (choice.Weight or 0) - (if choice.Key == present then STAY else 0)
end

-- The nearest choice of each group. People get into a car at the door they stand
-- at, also while they look through it at the seat behind.
local function nearestOfGroups(
	choices: { Choice },
	from: Vector3,
	present: string?
): { [unknown]: Choice? }
	local nearest: { [unknown]: Choice? } = {}
	local least: { [unknown]: number? } = {}
	for _, choice in choices do
		local group = choice.Group
		if group == nil then
			continue
		end
		local distance = (choice.At - from).Magnitude + handicapOf(choice, present)
		if distance < (least[group] or math.huge) then
			nearest[group] = choice
			least[group] = distance
		end
	end
	return nearest
end

--[[
	The key of the choice the player means, or nil when there is none: the
	nearest one they look at. The one with the key present stays until another
	is clearly better.
]]
function Module.choose(choices: { Choice }, from: Vector3, view: CFrame, present: string?): string?
	local nearest = nearestOfGroups(choices, from, present)
	local best: string? = nil
	local lightest = math.huge
	for _, choice in choices do
		if choice.Group ~= nil and nearest[choice.Group] ~= choice then
			continue
		end
		local weight = Module.weigh(choice.At, from, view) + handicapOf(choice, present)
		if weight < lightest then
			best = choice.Key
			lightest = weight
		end
	end
	return best
end

--[[
	Whether somebody who looks this way has turned to something, as people do with
	what they want to use. How high it is makes no difference.
]]
function Module.isFaced(at: Vector3, from: Vector3, look: Vector3): boolean
	local way, ahead = (at - from) * FLAT, look * FLAT
	if way.Magnitude < NO_WAY or ahead.Magnitude < NO_WAY then
		return true
	end
	return way:Angle(ahead) <= FACED
end

return Module
