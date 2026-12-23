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

export type Choice = {
	Key: string, -- stays the same while it is about the same thing
	At: Vector3,
	-- Studs that count against it, for one the player means less often.
	Weight: number?,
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

--[[
	The key of the choice the player means, or nil when there is none: the
	nearest one they look at. The one with the key present stays until another
	is clearly better.
]]
function Module.choose(choices: { Choice }, from: Vector3, view: CFrame, present: string?): string?
	local best: string? = nil
	local lightest = math.huge
	for _, choice in choices do
		local weight = Module.weigh(choice.At, from, view) + (choice.Weight or 0)
		if choice.Key == present then
			weight -= STAY
		end
		if weight < lightest then
			best = choice.Key
			lightest = weight
		end
	end
	return best
end

return Module
