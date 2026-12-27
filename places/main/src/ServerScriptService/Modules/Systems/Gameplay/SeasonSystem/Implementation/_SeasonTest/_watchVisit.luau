--!strict

export type Visit = {
	-- Whether the year turns or the whole test runs right now
	IsBusy: () -> boolean,
	IsAnybodyThere: () -> boolean,
	-- Runs once after each visit, when the last one is gone.
	GiveBack: () -> (),
}

-- Answers the function that looks whether a visit to the season map is over.
-- Call it again and again.
local function watchVisit(visit: Visit): () -> ()
	local wasThere = false
	return function()
		if visit.IsAnybodyThere() then
			wasThere = true
		elseif wasThere and not visit.IsBusy() then
			wasThere = false
			visit.GiveBack()
		end
	end
end

return watchVisit
