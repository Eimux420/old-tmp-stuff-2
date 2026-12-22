--!strict

--[[
	The rules for turning bolts, with no Roblox objects in them. The server
	times every bolt with them, and the client shows the same answer at once
	(file 04, section 7.3).

	A part's bolts are one text with a digit for each bolt, from 0 (loose) to
	8 (tight), as a farm's save holds them: "8880".
]]

export type State = "Resting" | "Loose" | "Snug" | "Tight"

-- One bolt being turned. Its times are in the caller's own clock.
export type Turn = {
	From: number, -- the bolt's step when the turn began
	Sign: number, -- 1 tightens, -1 loosens
	-- Ahead of now when the player's last turn still has a step to finish.
	StartsAt: number,
	StepSeconds: number,
	Steps: number, -- how many steps this turn does
}

-- One turn of one part's bolt, with the steps already counted.
export type Job = {
	Uid: string,
	Bolt: number,
	Turn: Turn,
	Done: number,
}

--[[
	What one player turns: the bolt they are on, and at most one more that
	starts when it is done. So nobody turns two bolts at once, however fast
	they switch.
]]
export type Queue = { Job }

-- Steps in one bolt: an eighth of a turn each.
const STEPS = 8
-- The part of a step someone may be late in letting go. Whoever lets go right
-- on a click does not get one step more.
const LATE = 0.15
-- Keeps rounding from holding back a step that is just done.
const HAIR = 1e-6
const ZERO = string.byte("0")
const MOST_JOBS = 2

local Module = {}

Module.StepsPerBolt = STEPS

-- The bolts of a part that was just put in place.
function Module.loose(count: number): string
	return string.rep("0", count)
end

function Module.stepOf(bolts: string, bolt: number): number
	return string.byte(bolts, bolt) - ZERO
end

function Module.withStep(bolts: string, bolt: number, step: number): string
	return string.sub(bolts, 1, bolt - 1) .. step .. string.sub(bolts, bolt + 1)
end

--[[
	The bolt score, from 0 to 1. A part that is not held by bolts counts as
	tight.
]]
function Module.score(bolts: string): number
	if #bolts == 0 then
		return 1
	end
	local done = 0
	for bolt = 1, #bolts do
		done += Module.stepOf(bolts, bolt)
	end
	return done / (#bolts * STEPS)
end

function Module.state(bolts: string): State
	local score = Module.score(bolts)
	if score == 0 then
		return "Resting"
	elseif score < 0.5 then
		return "Loose"
	elseif score < 1 then
		return "Snug"
	end
	return "Tight"
end

--[[
	Starts turning a bolt all the way to one end. Gives nil when it is there
	already.
]]
function Module.begin(step: number, sign: number, boltSeconds: number, startsAt: number): Turn?
	local steps = if sign > 0 then STEPS - step else step
	if steps == 0 then
		return nil
	end
	return {
		From = step,
		Sign = sign,
		StartsAt = startsAt,
		StepSeconds = boltSeconds / STEPS,
		Steps = steps,
	}
end

-- The step the bolt is at once the turn is over.
function Module.endStep(turn: Turn): number
	return turn.From + turn.Sign * turn.Steps
end

-- How many steps a turn has done, with the part of the step it is in.
function Module.progress(turn: Turn, now: number): number
	return math.clamp((now - turn.StartsAt) / turn.StepSeconds, 0, turn.Steps)
end

-- How many whole steps a turn has done.
function Module.done(turn: Turn, now: number): number
	return math.floor(math.min(Module.progress(turn, now) + HAIR, turn.Steps))
end

function Module.stepAt(turn: Turn, now: number): number
	return turn.From + turn.Sign * Module.done(turn, now)
end

function Module.endsAt(turn: Turn): number
	return turn.StartsAt + turn.Steps * turn.StepSeconds
end

--[[
	After how many steps a turn should end when the player lets go now. A step
	that has begun is always finished, so a quick tap is one step.
]]
function Module.letGo(turn: Turn, now: number): number
	local begun = math.ceil((now - turn.StartsAt) / turn.StepSeconds - LATE)
	return math.clamp(begun, 1, turn.Steps)
end

--[[
	Ends a turn after this many steps. It can only end sooner than it would
	have, and never takes back a step it has done.
]]
function Module.stopAfter(turn: Turn, steps: number, now: number)
	turn.Steps = math.clamp(steps, math.max(1, Module.done(turn, now)), turn.Steps)
end

--[[
	Adds a turn of a bolt that is at step now. The bolt before it is let go
	of, and the new one starts when that one's last step is done. Gives nil
	when two are waiting already, or when the bolt cannot go further.
]]
function Module.push(
	queue: Queue,
	uid: string,
	bolt: number,
	step: number,
	sign: number,
	boltSeconds: number,
	now: number
): Turn?
	if #queue >= MOST_JOBS then
		return nil
	end
	local from = step
	local startsAt = now
	local last = queue[#queue]
	if last then
		Module.stopAfter(last.Turn, Module.letGo(last.Turn, now), now)
		startsAt = math.max(now, Module.endsAt(last.Turn))
		if last.Uid == uid and last.Bolt == bolt then
			from = Module.endStep(last.Turn)
		end
	end
	local turn = Module.begin(from, sign, boltSeconds, startsAt)
	if turn then
		table.insert(queue, { Uid = uid, Bolt = bolt, Turn = turn, Done = 0 })
	end
	return turn
end

--[[
	Counts the steps done by now. moved gets each job whose bolt went on, with
	the bolt's new step, and ended gets each job that is over.
]]
function Module.run(
	queue: Queue,
	now: number,
	moved: (job: Job, step: number) -> (),
	ended: (job: Job, queue: Queue) -> ()
)
	while queue[1] do
		local job = queue[1]
		local done = Module.done(job.Turn, now)
		if done > job.Done then
			job.Done = done
			moved(job, Module.stepAt(job.Turn, now))
		end
		if done < job.Turn.Steps then
			return
		end
		table.remove(queue, 1)
		ended(job, queue)
	end
end

return Module
