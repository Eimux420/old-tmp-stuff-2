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
		PlotOf: { [string]: string? },
		-- The farms on a plot that have been built, in the order they were
		Built: { string },
		-- The farms that stand and whose owner has gone, in the order they were built
		-- or left
		Going: { string },
		-- The farms whose owner has gone, also while they are still being built
		HasStopped: { [string]: boolean? },
		-- The farms without a plot, in the order they came
		Line: { string },
		-- Where the player of a farm in the line is a guest
		Hosts: { [string]: string? },
	},
	Module
))

function Module.new(plots: { string }): PlotBook
	return setmetatable({
		Plots = plots,
		PlotOf = {},
		Built = {},
		Going = {},
		HasStopped = {},
		Line = {},
		Hosts = {},
	}, Module)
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
	for _, plot in self.PlotOf :: { [string]: string } do
		isTaken[plot] = true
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
end

--[[
	A farm comes, with its owner. Gives its plot, or nil when it has to wait for one.
	A farm that is here already keeps what it has.
]]
function Module.Come(self: PlotBook, farmId: string): string?
	self.HasStopped[farmId] = nil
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
	A farm has been built on its plot, so guests can come to it. When its owner left
	meanwhile, it goes again soon.
]]
function Module.Build(self: PlotBook, farmId: string)
	if self.PlotOf[farmId] == nil then
		return
	end
	local list = if self.HasStopped[farmId] then self.Going else self.Built
	if not table.find(list, farmId) then
		removeFrom(self.Going, farmId)
		table.insert(list, farmId)
	end
end

--[[
	The owner of a farm has gone. Its guests stay, and new ones come only while no
	other farm stands.
]]
function Module.StopHosting(self: PlotBook, farmId: string)
	if self.PlotOf[farmId] then
		self.HasStopped[farmId] = true
	end
	if removeFrom(self.Built, farmId) then
		table.insert(self.Going, farmId)
	end
end

--[[
	A farm leaves. Gives the plot it had, and the farm that has it now: the first
	one in the line, or nil when nobody waits.
]]
function Module.Leave(self: PlotBook, farmId: string): (string?, string?)
	local plot = self.PlotOf[farmId]
	self.PlotOf[farmId] = nil
	self.Hosts[farmId] = nil
	self.HasStopped[farmId] = nil
	removeFrom(self.Built, farmId)
	removeFrom(self.Going, farmId)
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
	A guest is on the farm that has stood longest, and stays there for as long as it
	is here. When every farm that stands is about to go, it is the one that goes last:
	better a warm house for a minute than a dark screen. They have no host while none
	stands yet, and then this gives their own farm, which doesn't stand either.
]]
function Module.HomeOf(self: PlotBook, farmId: string): string
	if self.PlotOf[farmId] or not table.find(self.Line, farmId) then
		return farmId
	end
	local host = self.Hosts[farmId]
	if host == nil or self.PlotOf[host] == nil then
		host = self.Built[1] or self.Going[#self.Going]
		self.Hosts[farmId] = host
	end
	return host or farmId
end

return Module
