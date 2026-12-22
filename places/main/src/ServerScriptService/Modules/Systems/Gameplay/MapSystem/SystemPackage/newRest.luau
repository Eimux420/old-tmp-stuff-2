--!strict

-- Seconds of work between two pauses
const WORK = 0.02

--[[
	Makes a function that a long piece of work calls between its steps. It waits
	a moment now and then, so the server goes on with the game.
]]
local function newRest(): () -> ()
	local from = os.clock()
	return function()
		if os.clock() - from > WORK then
			task.wait()
			from = os.clock()
		end
	end
end

return newRest
