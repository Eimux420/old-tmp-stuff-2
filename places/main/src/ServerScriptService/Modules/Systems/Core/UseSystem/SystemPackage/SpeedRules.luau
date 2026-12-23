--!strict

--[[
	How fast a player goes on foot. The numbers come from the game's setup, in
	studs a second.
]]
local Module = {}

export type SlowDown = {
	-- What is left of the speed, from above 0 to 1.
	Factor: number?,
	NoRun: boolean?,
	NoJump: boolean?,
}

-- What something this heavy in the hands does to a player.
export type Load = { From: number, SlowDown: SlowDown }

export type Numbers = {
	Walk: number,
	Run: number,
	WalkOnIce: number,
	-- Nobody gets slower than this, however many slow-downs they have.
	Least: number,
	-- By the weight they begin at, in kg.
	Loads: { Load },
}

-- All slow-downs of a player in one.
export type Total = { Factor: number, NoRun: boolean, NoJump: boolean }

--[[
	Joins the slow-downs of a player. They multiply, so two small ones never
	make one that stops the player.
]]
function Module.join(slowDowns: { [string]: SlowDown? }): Total
	local total: Total = { Factor = 1, NoRun = false, NoJump = false }
	for _, slowDown in slowDowns do
		if slowDown then
			total.Factor *= slowDown.Factor or 1
			total.NoRun = total.NoRun or slowDown.NoRun == true
			total.NoJump = total.NoJump or slowDown.NoJump == true
		end
	end
	return total
end

--[[
	The speed of a player with these slow-downs. On ice they lose the same part
	of it whether they walk or run.
]]
function Module.speed(numbers: Numbers, isRunning: boolean, isOnIce: boolean, total: Total): number
	local speed = if isRunning and not total.NoRun then numbers.Run else numbers.Walk
	if isOnIce then
		speed *= numbers.WalkOnIce / numbers.Walk
	end
	return math.max(speed * total.Factor, numbers.Least)
end

--[[
	What carrying this many kg does to a player, or nil for something light.
]]
function Module.slowDownOf(numbers: Numbers, weight: number): SlowDown?
	local heaviest: Load? = nil
	for _, load in numbers.Loads do
		if weight >= load.From and (heaviest == nil or load.From > heaviest.From) then
			heaviest = load
		end
	end
	return if heaviest then heaviest.SlowDown else nil
end

return Module
