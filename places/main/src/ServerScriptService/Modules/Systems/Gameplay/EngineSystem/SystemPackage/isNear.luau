--!strict

-- What shows already stays until it is this much farther away than its reach.
-- Without that, somebody who stands right at the edge would switch it all the time.
const SLACK = 1.15

--[[
	Whether something shows that reaches this many studs, and showed before or not.
]]
local function isNear(distance: number, reach: number, didShow: boolean): boolean
	return distance <= if didShow then reach * SLACK else reach
end

return isNear
