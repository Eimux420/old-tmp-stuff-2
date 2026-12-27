--!strict

const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const NoteCatalog = require("./NoteCatalog")
const NoteRules = require("./NoteRules")

type Story = NoteRules.Story

--[[
	What a farm's record holds of Halvor's notes. The story belongs to the farm, so
	a friend sees the same goal.
]]
local Module: SaveTypes.Drawer<Story> = {
	Record = "Farm",
	Name = "story",
	IsAlwaysThere = true,
	Blank = NoteRules.new,
	Problem = function(story: Story): string?
		if typeof(story.note) ~= "string" or NoteRules.indexOf(story.note) == nil then
			return `there is no note {story.note}`
		elseif typeof(story.facts) ~= "table" then
			return `its facts are {story.facts}`
		elseif story.thanked ~= nil and story.thanked ~= true then
			return `its thanked is {story.thanked}`
		end
		for fact, isTrue in story.facts do
			if not NoteCatalog.isFact(fact) or isTrue ~= true then
				return `its fact {fact} is {isTrue}`
			end
		end
		return nil
	end,
	-- A note or a fact that the game no longer has must not close a farm.
	Mend = function(story: Story): (Story, { string })
		local mended = NoteRules.new()
		local notes: { string } = {}
		if typeof(story.note) == "string" and NoteRules.indexOf(story.note) then
			mended.note = story.note
		else
			table.insert(notes, `the note {story.note} is gone, so the story starts again`)
		end
		if typeof(story.facts) == "table" then
			for fact, isTrue in story.facts do
				if NoteCatalog.isFact(fact) and isTrue == true then
					mended.facts[fact] = true
				else
					table.insert(notes, `the fact {fact} = {isTrue} is left out`)
				end
			end
		end
		-- A save from before the thank-you card has nothing there.
		if story.thanked == true then
			mended.thanked = true
		elseif story.thanked ~= nil then
			table.insert(notes, `its thanked = {story.thanked} is left out`)
		end
		return mended, notes
	end,
}

return Module
