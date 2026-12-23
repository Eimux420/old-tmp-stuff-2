--!strict

--[[
	Who has which plot of a server, by the ids of farms and plots. A farm comes
	with its player and leaves with them. While every plot is taken, the farms
	that come wait in a line, and their players are guests on another farm.
]]
local Module = {}
Module.__index = Module

export type PlotBook = typeof(setmetatable(
	{} :: {
		-- The best one first
		Plots: { string },
		-- The farms that have a plot, in the order they got it
		Holders: { string },
		PlotOf: { [string]: string? },
		-- The farms without a plot, in the order they came
		Line: { string },
		-- Where the player of a farm in the line is a guest
		Hosts: { [string]: string? },
	},
	Module
))

function Module.new(plots: { string }): PlotBook
	return setmetatable({ Plots = plots, Holders = {}, PlotOf = {}, Line = {}, Hosts = {} }, Module)
end

local function removeFrom(list: { string }, farmId: string): boolean
	local index = table.find(list, farmId)
	if index then
		table.remove(list, index)
	end
	return index ~= nil
end

--[[
	The plots that nobody has, the best one first.
]]
function Module.GetFree(self: PlotBook): { string }
	local isTaken: { [string]: boolean? } = {}
	for _, farmId in self.Holders do
		isTaken[self.PlotOf[farmId] :: string] = true
	end
	local free: { string } = {}
	for _, plot in self.Plots do
		if not isTaken[plot] then
			table.insert(free, plot)
		end
	end
	return free
end

local function give(self: PlotBook, farmId: string, plot: string)
	self.PlotOf[farmId] = plot
	self.Hosts[farmId] = nil
	table.insert(self.Holders, farmId)
end

--[[
	A farm comes. Gives its plot, or nil when it has to wait for one. A farm that is
	here already keeps what it has.
]]
function Module.Come(self: PlotBook, farmId: string): string?
	local plot = self.PlotOf[farmId]
	if plot or table.find(self.Line, farmId) then
		return plot
	end
	local free = self:GetFree()[1]
	if free then
		give(self, farmId, free)
	else
		table.insert(self.Line, farmId)
	end
	return free
end

--[[
	A farm leaves. Gives the plot it had, and the farm that has it now: the first
	one in the line, or nil when nobody waits.
]]
function Module.Leave(self: PlotBook, farmId: string): (string?, string?)
	local plot = self.PlotOf[farmId]
	self.PlotOf[farmId] = nil
	self.Hosts[farmId] = nil
	removeFrom(self.Holders, farmId)
	removeFrom(self.Line, farmId)
	local nextFarm = self.Line[1]
	if plot and nextFarm then
		table.remove(self.Line, 1)
		give(self, nextFarm, plot)
		return plot, nextFarm
	end
	return plot, nil
end

--[[
	The farm where the player of this one is at home: their own, if it has a plot.
	A guest is on the farm that has been here longest, and stays there for as long as
	it is here. A farm that never came is at home on its own.
]]
function Module.HomeOf(self: PlotBook, farmId: string): string
	if self.PlotOf[farmId] or not table.find(self.Line, farmId) then
		return farmId
	end
	local host = self.Hosts[farmId]
	if host == nil or self.PlotOf[host] == nil then
		host = self.Holders[1]
		self.Hosts[farmId] = host
	end
	return host or farmId
end

return Module
