--!strict

--[[
	Sums with money. Money is in whole dalers (D), and nobody owes any here.
]]
local Module = {}

-- What a player's save holds of it
export type Money = {
	cash: number, -- in daler
}

local function checkAmount(amount: number)
	-- NaN fails every comparison, so it ends up here too.
	if not (amount > 0 and amount < math.huge and amount % 1 == 0) then
		error(`[Money] {amount} is no amount of whole dalers`, 3)
	end
end

--[[
	What is left after paying, or nil when it isn't enough.
]]
function Module.pay(cash: number, amount: number): number?
	checkAmount(amount)
	return if cash >= amount then cash - amount else nil
end

--[[
	What a player has once they got this much.
]]
function Module.earn(cash: number, amount: number): number
	checkAmount(amount)
	return cash + amount
end

--[[
	An amount as a player reads it, such as "1,250 D".
]]
function Module.words(cash: number): string
	local backwards = string.reverse(string.format("%d", cash))
	local inThrees = string.gsub(backwards, "%d%d%d", "%0,")
	local words = string.gsub(string.reverse(inThrees), "^,", "")
	return `{words} D`
end

return Module
