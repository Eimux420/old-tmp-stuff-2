--!strict

const UseRules = require("../UseRules")
const UseSharedService = require("../UseSharedService")
const Uses = require("./_Uses")

--[[
	What the button says to a player with full hands at something that needs them
	empty: "Put the battery down first". It says so to somebody who has come there
	with the thing, and not to somebody on their way past.
]]
local Module = {}
Module.__index = Module

-- How near they have to be, in studs. The usual reach is more.
const CLOSE = 5
-- How far they have to have carried the thing, in studs. Somebody who has just
-- bought a battery still faces the other goods, and should not put it down.
const CARRIED = 5

export type FullHands = typeof(setmetatable(
	{} :: {
		IsCarrying: boolean,
		-- Where they took the thing, or nil once they have carried it off.
		TookAt: Vector3?,
	},
	Module
))

function Module.new(): FullHands
	return setmetatable({ IsCarrying = false, TookAt = nil :: Vector3? }, Module)
end

--[[
	Follows the player: whether they carry something, and where they are.
]]
function Module.Follow(self: FullHands, isCarrying: boolean, from: Vector3)
	local tookAt = self.TookAt
	if isCarrying and not self.IsCarrying then
		self.TookAt = from
	elseif tookAt and (from - tookAt).Magnitude > CARRIED then
		self.TookAt = nil
	end
	self.IsCarrying = isCarrying
end

--[[
	Those of the uses that the player has come to with full hands.
]]
function Module.CameTo(
	self: FullHands,
	uses: { Uses.Use },
	from: Vector3,
	view: CFrame
): { Uses.Use }
	local cameTo: { Uses.Use } = {}
	if not self.IsCarrying or self.TookAt then
		return cameTo
	end
	for _, use in uses do
		local isClose = UseSharedService.isInReach(use.Place, from, CLOSE)
		if isClose and UseRules.isFaced(UseSharedService.positionOf(use.Place), from, view) then
			table.insert(cameTo, use)
		end
	end
	return cameTo
end

--[[
	What a use turns into for full hands: a few words, and nothing to press. name
	is what they hold, or nil when nobody knows.
]]
function Module.refusal(use: Uses.Use, name: string?): Uses.Use
	local thing = if name then `the {name}` else "that"
	return {
		Key = use.Key,
		Place = use.Place,
		Text = `Put {thing} down first`,
		Look = "Blocked",
		Press = function() end,
	}
end

return Module
