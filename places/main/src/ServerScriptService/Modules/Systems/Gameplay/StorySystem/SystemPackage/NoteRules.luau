--!strict

const NoteCatalog = require("./NoteCatalog")

type Note = NoteCatalog.Note

const WHEELS = "wheels"

--[[
	Which of Halvor's notes a farm reads, and when the next one comes. A farm's
	story changes in place, because it is what the farm saves.
]]
local Module = {}

export type Story = {
	-- The id of the note that hangs there now
	note: string,
	-- Everything that is true so far, also what a later note asks for
	facts: { [string]: boolean? },
	-- True once the owner got the thank-you card, and nil before
	thanked: boolean?,
}

-- The facts that some system of the game can report. A goal that is not built yet
-- would keep every player at the same note, so it counts as done.
export type Built = { [string]: boolean? }

function Module.new(): Story
	return { note = NoteCatalog.Notes[1].Id, facts = {} }
end

--[[
	The place of a note in the list, or nil when there is no such note.
]]
function Module.indexOf(id: string): number?
	for index, note in NoteCatalog.Notes do
		if note.Id == id then
			return index
		end
	end
	return nil
end

function Module.current(story: Story): Note
	return NoteCatalog.Notes[Module.indexOf(story.note) or 1]
end

--[[
	How many facts of the note are true, of those that the game can report.
]]
function Module.count(story: Story, built: Built): (number, number)
	local done, all = 0, 0
	for _, fact in Module.current(story).Facts do
		if built[fact] then
			all += 1
			done += if story.facts[fact] then 1 else 0
		end
	end
	return done, all
end

--[[
	Goes on to the first note that still has something to do. Answers whether that
	is another one than before. The last note stays.
]]
function Module.settle(story: Story, built: Built): boolean
	local before = story.note
	for index = Module.indexOf(before) or 1, #NoteCatalog.Notes do
		story.note = NoteCatalog.Notes[index].Id
		local done, all = Module.count(story, built)
		if done < all then
			break
		end
	end
	return story.note ~= before
end

--[[
	Takes in that a fact is true, or not true any more, such as a wheel that came
	off again. A note that is done stays done. Answers whether anything changed.
]]
function Module.tell(story: Story, fact: string, isTrue: boolean, built: Built): boolean
	if (story.facts[fact] == true) == isTrue then
		return false
	end
	story.facts[fact] = if isTrue then true else nil
	Module.settle(story, built)
	return true
end

--[[
	Goes on to the next note, whatever its goal says. It is for the test panel.
	Answers whether there was a next one.
]]
function Module.skip(story: Story, built: Built): boolean
	local index = Module.indexOf(story.note) or 1
	local nextNote = NoteCatalog.Notes[index + 1]
	if nextNote == nil then
		return false
	end
	story.note = nextNote.Id
	Module.settle(story, built)
	return true
end

--[[
	Takes in that the owner gets the thank-you card now. Answers whether they may,
	because it comes once in the life of a farm.
]]
function Module.thank(story: Story): boolean
	if story.thanked then
		return false
	end
	story.thanked = true
	return true
end

--[[
	The line for a player who fits the first wheel, in three steps, or nil when this
	is no time for the lesson. The first tight wheel ends it.
]]
function Module.lesson(
	story: Story,
	built: Built,
	isHoldingWheel: boolean,
	isWheelOnCar: boolean
): string?
	local done, all = Module.count(story, built)
	if story.note ~= WHEELS or all == 0 or done > 0 then
		return nil
	elseif isHoldingWheel then
		return "Step 2 of 3: Put the wheel on the Kettu"
	elseif isWheelOnCar then
		return "Step 3 of 3: Work on the wheel, four nuts"
	end
	return "Step 1 of 3: Take a wheel from the barn wall"
end

--[[
	The line on the screen, such as "Wheels 2 of 4", or nil when there is nothing
	left to do.
]]
function Module.line(story: Story, built: Built): string?
	local goal = Module.current(story).Goal
	if goal == nil then
		return nil
	end
	local done, all = Module.count(story, built)
	return if all > 1 then `{goal} {done} of {all}` else goal
end

return Module
