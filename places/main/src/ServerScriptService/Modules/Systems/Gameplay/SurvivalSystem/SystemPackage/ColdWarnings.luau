--!strict

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")

--[[
	What the screen says in words to somebody who gets cold, once on the way down
	for each step.
]]
local Module = {}

const WARM = 0
-- The higher, the colder
const RANKS: { [Needs.WarmthStage]: number } = {
	Warm = WARM,
	Chilly = 1,
	Shivering = 2,
	Frostnip = 3,
}

const WORDS: { [Needs.WarmthStage]: string } = {
	Shivering = "You are freezing. Warm up at a stove or in a running van",
	Frostnip = "Your fingers are stiff. You can't run until you are warm",
}

--[[
	Gives a function that hears each stage the player comes to, and answers with
	the words to show, or nil. It says nothing twice until they were warm again,
	or somebody at the edge of two stages would read it over and over.
]]
function Module.new(): (stage: Needs.WarmthStage) -> string?
	local coldest = WARM
	return function(stage: Needs.WarmthStage): string?
		local rank = RANKS[stage]
		if rank == WARM then
			coldest = rank
		end
		if rank <= coldest then
			return nil
		end
		coldest = rank
		return WORDS[stage]
	end
end

return Module
