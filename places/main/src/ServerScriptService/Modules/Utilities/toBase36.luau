--!strict

const LETTERS = "0123456789abcdefghijklmnopqrstuvwxyz"

--[[
	Writes a whole number from 0 up with digits and small letters, which is
	shorter: 26,001 is "k29".
]]
local function toBase36(number: number): string
	-- NaN and infinity have no remainder of 0 either.
	if number % 1 ~= 0 or number < 0 then
		error(`{number} is no whole number from 0 up`, 2)
	end
	local text = ""
	local left = number
	repeat
		local digit = left % #LETTERS
		text = string.sub(LETTERS, digit + 1, digit + 1) .. text
		left = left // #LETTERS
	until left == 0
	return text
end

return toBase36
