--!strict

const GoalRules = require("./GoalRules")
const NoteCatalog = require("./NoteCatalog")
const NoteRules = require("./NoteRules")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")

type Story = NoteRules.Story

--[[
	Halvor's notes on every farm that stands: which one hangs there, and how far
	its goal is. The systems of the game tell it what happened:

		StoryServerService:AddFacts({ NoteCatalog.Stove }) -- in Init
		StoryServerService:Tell(farmId, NoteCatalog.Stove, true)
]]
local Module = {}

-- The story of a farm is different from before: another note, or another count.
Module.Changed = Signal.new() :: Signal.Signal<string>

type Reader = (farmId: string) -> Story?

const built: NoteRules.Built = {}
local readStory: Reader? = nil

--[[
	The game supplies where the story of a farm is kept.
]]
function Module:SetReader(reader: Reader)
	readStory = reader
end

--[[
	Says that the game can report these facts now. Until then a note doesn't wait
	for them. Call it in Init, before the first farm comes.
]]
function Module:AddFacts(facts: { string })
	for _, fact in facts do
		-- A farm with an unknown fact could not be saved.
		assert(NoteCatalog.isFact(fact), `no note asks for {fact}`)
		built[fact] = true
	end
end

--[[
	The story of a farm, or nil while the farm isn't on this server. Only this
	service changes it.
]]
function Module:GetStory(farmId: string): Story?
	return if readStory then readStory(farmId) else nil
end

--[[
	The goal of a farm in one line, or nil when nothing is left to do.
]]
function Module:GetLine(farmId: string): string?
	local story = Module:GetStory(farmId)
	return if story then NoteRules.line(story, built) else nil
end

--[[
	What stands on the goal card of one of a farm's players, or nil when nothing is left
	to do. look is what that player does right now.
]]
function Module:GetGoal(farmId: string, look: GoalRules.Look): GoalRules.Goal?
	local story = Module:GetStory(farmId)
	return if story then GoalRules.goal(story, built, look) else nil
end

--[[
	Looks which note a farm needs that just came. The game may have learned
	something new since it was saved.
]]
function Module:Open(farmId: string)
	local story = Module:GetStory(farmId)
	if story then
		NoteRules.settle(story, built)
		Module.Changed:Fire(farmId)
	end
end

--[[
	Takes in that something is true on a farm, or isn't any more.
]]
function Module:Tell(farmId: string, fact: string, isTrue: boolean)
	assert(built[fact], `AddFacts comes before the news about {fact}`)
	local story = Module:GetStory(farmId)
	if story and NoteRules.tell(story, fact, isTrue, built) then
		Module.Changed:Fire(farmId)
	end
end

--[[
	Takes in that the owner of a farm gets the thank-you card now. Answers whether
	they may: it comes once in the life of a farm.
]]
function Module:Thank(farmId: string): boolean
	local story = Module:GetStory(farmId)
	return story ~= nil and NoteRules.thank(story)
end

--[[
	Goes on to the next note, for the test panel.
]]
function Module:Skip(farmId: string)
	local story = Module:GetStory(farmId)
	if story and NoteRules.skip(story, built) then
		Module.Changed:Fire(farmId)
	end
end

return Module
