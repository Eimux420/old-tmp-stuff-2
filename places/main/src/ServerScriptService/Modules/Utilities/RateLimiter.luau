--!strict

local Module = {}
Module.__index = Module

export type RateLimiter = typeof(setmetatable(
	{} :: {
		PerSecond: number,
		Burst: number,
		Tokens: number,
		LastTime: number?,
	},
	Module
))

--[[
	A token bucket: up to burst requests at once, refilling at perSecond.
	Callers pass the time, so one limiter works with any clock.
]]
function Module.new(perSecond: number, burst: number): RateLimiter
	local self = {
		PerSecond = perSecond,
		Burst = burst,
		Tokens = burst,
		LastTime = nil,
	}

	return setmetatable(self, Module)
end

--[[
	Returns true and spends a token when one is left at time now (in seconds),
	or returns false and spends nothing.
]]
function Module.TryConsume(self: RateLimiter, now: number): boolean
	local lastTime = self.LastTime
	if lastTime then
		local refill = math.max(now - lastTime, 0) * self.PerSecond
		self.Tokens = math.min(self.Tokens + refill, self.Burst)
	end
	self.LastTime = now

	if self.Tokens < 1 then
		return false
	end

	self.Tokens -= 1
	return true
end

return Module
