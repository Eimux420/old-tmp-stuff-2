--!strict

const FoodCatalog = require("./FoodCatalog")

--[[
	What is in a player's backpack. It is only a list with eight places, and one
	food takes one place, however many portions are left of it.
]]
local Module = {}

-- One place. The keys are in the save.
export type Place = { id: string, left: number }
export type Contents = { Place }

export type Answer = {
	-- The backpack afterwards, or nil when nothing changed
	Contents: Contents?,
	-- Why not, in words for the player
	No: string?,
}

Module.Places = 8

--[[
	How many portions of a food are in there, in all its places.
]]
function Module.count(contents: Contents, id: string): number
	local portions = 0
	for _, place in contents do
		if place.id == id then
			portions += place.left
		end
	end
	return portions
end

--[[
	Whether there is something against hunger in there. A coffee is no food.
]]
function Module.hasFood(contents: Contents): boolean
	for _, place in contents do
		local food = FoodCatalog.getById(place.id)
		if food and not food.IsDrink then
			return true
		end
	end
	return false
end

--[[
	Whether somebody ate from a food in there and left the rest.
]]
function Module.isBegun(contents: Contents): boolean
	for _, place in contents do
		local food = FoodCatalog.getById(place.id)
		if food and place.left < food.Portions then
			return true
		end
	end
	return false
end

--[[
	Puts one whole food in, behind all the others.
]]
function Module.add(contents: Contents, id: string): Answer
	local food = FoodCatalog.getById(id)
	assert(food, `{id} is no food`)
	if #contents >= Module.Places then
		return { No = "Your backpack is full. Eat something first." }
	end
	local new = table.clone(contents)
	table.insert(new, { id = id, left = food.Portions })
	return { Contents = new }
end

-- Which place of this food to eat from: the one with the least left, so that an
-- open bread is finished before the next.
local function findOpen(contents: Contents, id: string): number?
	local found: number? = nil
	for index, place in contents do
		if place.id == id and (found == nil or place.left < contents[found].left) then
			found = index
		end
	end
	return found
end

--[[
	Takes one portion of a food out. An empty place closes up.
]]
function Module.eat(contents: Contents, id: string): Answer
	local index = findOpen(contents, id)
	if index == nil then
		return { No = "You have none left." }
	end
	local new = table.clone(contents)
	local left = contents[index].left - 1
	if left > 0 then
		new[index] = { id = id, left = left }
	else
		table.remove(new, index)
	end
	return { Contents = new }
end

--[[
	The id of the food with which somebody can learn to eat: the first one against hunger
	in the open backpack. It is nil without one, and also when a bite is gone from
	something, because then they know how.
]]
function Module.firstMeal(contents: Contents): string?
	for _, place in contents do
		local food = FoodCatalog.getById(place.id)
		if food and place.left < food.Portions then
			return nil
		end
	end
	for _, food in FoodCatalog.List do
		if food.Gains.Hunger and Module.count(contents, food.Id) > 0 then
			return food.Id
		end
	end
	return nil
end

return Module
