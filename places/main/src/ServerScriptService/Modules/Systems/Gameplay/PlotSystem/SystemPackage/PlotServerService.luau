--!strict

const Directions =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Directions")
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const PlotBook = require("./PlotBook")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

type Plot = MapCatalog.Plot

--[[
	Which plot each player's farm has on this server. A player gets the free one
	nearest to the village as soon as they join, before their save is open. While
	none is free, they are a guest on another farm.

	The farm system says who comes and who has gone, and builds on the plots.
]]
local Module = {
	-- A farm that waited in the line has a plot now.
	Given = Signal.new() :: Signal.Signal<string, Plot>,
	-- Nobody has this plot any more.
	Freed = Signal.new() :: Signal.Signal<Plot>,
}

const byId: { [string]: Plot } = {}
for _, plot in MapCatalog.Plots do
	byId[plot.Id] = plot
end

-- The road is closed at both ends, so there is only one way from the village.
local function awayFromVillage(plot: Plot): number
	return math.abs(Directions.getJunction(plot.Lane) - MapCatalog.VillageAlong)
end

local function newBook(): PlotBook.PlotBook
	local plots = table.clone(MapCatalog.Plots)
	table.sort(plots, function(a: Plot, b: Plot)
		return awayFromVillage(a) < awayFromVillage(b)
	end)
	local ids: { string } = {}
	for _, plot in plots do
		table.insert(ids, plot.Id)
	end
	return PlotBook.new(ids)
end

const book = newBook()
-- Whose visit each farm belongs to. A player can be back before the server knows
-- that they left.
const visitors: { [string]: Player? } = {}
-- The farms that have something on their plot, so nobody else can have it
const kept: { [string]: boolean? } = {}

-- Gives the plot of a farm away, or takes it out of the line, once its player has
-- gone and nothing of it stands there.
local function freeIfEmpty(farmId: string)
	if visitors[farmId] or kept[farmId] then
		return
	end
	local plotId, nextFarm = book:Leave(farmId)
	if plotId == nil then
		return
	elseif nextFarm then
		Module.Given:Fire(nextFarm, byId[plotId])
	else
		Module.Freed:Fire(byId[plotId])
	end
end

--[[
	A player is here. A second call in one visit does nothing.
]]
function Module:Come(player: Player)
	local farmId = ThingId.farmOfPlayer(player.UserId)
	visitors[farmId] = player
	book:Come(farmId)
end

--[[
	A player has gone. Their farm keeps its plot for as long as something of it
	stands there (Keep). It does nothing when they are back already.
]]
function Module:Leave(player: Player)
	local farmId = ThingId.farmOfPlayer(player.UserId)
	if visitors[farmId] == player then
		visitors[farmId] = nil
		freeIfEmpty(farmId)
	end
end

--[[
	Says whether something of a farm stands on its plot. The farm system calls it.
]]
function Module:Keep(farmId: string, isKept: boolean)
	kept[farmId] = if isKept then true else nil
	freeIfEmpty(farmId)
end

--[[
	The owner of a farm has gone, and it will go too. New guests go elsewhere, if
	another farm stands.
]]
function Module:StopHosting(farmId: string)
	book:StopHosting(farmId)
end

--[[
	A farm stands on its plot. FarmServerService says so.
]]
function Module:Build(farmId: string)
	book:Build(farmId)
end

--[[
	The plot of a farm, or nil while it waits for one.
]]
function Module:PlotOf(farmId: string): Plot?
	local plotId = book.PlotOf[farmId]
	return if plotId then byId[plotId] else nil
end

--[[
	The plots that nobody has.
]]
function Module:GetFree(): { Plot }
	local free: { Plot } = {}
	for _, plotId in book:GetFree() do
		table.insert(free, byId[plotId])
	end
	return free
end

--[[
	The farm where a player is at home: their own, or the one where they are a guest.
	It may not stand yet.
]]
function Module:HomeOf(player: Player): string
	return book:HomeOf(ThingId.farmOfPlayer(player.UserId))
end

return Module
