--!strict

const UseRules = require("../UseRules")
const UseSharedService = require("../UseSharedService")
const Uses = require("./_Uses")

--[[
	What the button says to a player with full hands at something that needs them
	empty: "Put the battery down first". It says so to somebody who has come there
	with the thing and stands there, and not to somebody on their way past.
]]
local Module = {}
Module.__index = Module

-- How near they have to be, in studs. The usual reach is more.
const CLOSE = 5
-- How far they have to have carried the thing, in studs. Somebody who has just
-- bought a battery still faces the other goods, and should not put it down.
const CARRIED = 5
-- Slower than this, in studs a second, they stand. Turning on the spot moves
-- them a little, because of the thing in front of them.
const STILL = 3
-- How long they have to stand there, in seconds.
const STAND_TIME = 0.3

export type FullHands = typeof(setmetatable(
	{} :: {
		IsCarrying: boolean,
		-- Where they took the thing, or nil once they have carried it off.
		TookAt: Vector3?,
		-- When they last walked.
		WalkedAt: number,
	},
	Module
))

function Module.new(): FullHands
	return setmetatable({ IsCarrying = false, TookAt = nil :: Vector3?, WalkedAt = 0 }, Module)
end

--[[
	Follows the player: whether they carry something, where they are, and how fast
	they go in studs a second. now is the time by os.clock().
]]
function Module.Follow(
	self: FullHands,
	isCarrying: boolean,
	from: Vector3,
	speed: number,
	now: number
)
	local tookAt = self.TookAt
	if isCarrying and not self.IsCarrying then
		self.TookAt = from
	elseif tookAt and (from - tookAt).Magnitude > CARRIED then
		self.TookAt = nil
	end
	if speed > STILL then
		self.WalkedAt = now
	end
	self.IsCarrying = isCarrying
end

--[[
	Those of the uses that the player has come to with full hands. Their body or
	their camera is turned to them.
]]
function Module.CameTo(
	self: FullHands,
	uses: { Uses.Use },
	body: CFrame,
	view: CFrame,
	now: number
): { Uses.Use }
	local cameTo: { Uses.Use } = {}
	if not self.IsCarrying or self.TookAt or now - self.WalkedAt < STAND_TIME then
		return cameTo
	end
	local from = body.Position
	for _, use in uses do
		local at = UseSharedService.positionOf(use.Place)
		local isFaced = UseRules.isFaced(at, from, body.LookVector)
			or UseRules.isFaced(at, from, view.LookVector)
		if isFaced and UseSharedService.isInReach(use.Place, from, CLOSE) then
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
