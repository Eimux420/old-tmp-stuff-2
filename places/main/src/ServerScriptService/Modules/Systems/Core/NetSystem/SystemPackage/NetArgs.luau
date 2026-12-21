--!strict

const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")

const NetTypes = require("./NetTypes")

type Arg = NetTypes.Arg
type Kind = NetTypes.Kind
type Remote = NetTypes.Remote

-- A character takes at most 4 bytes, so text of more than 4 bytes for each
-- allowed character is too long before its characters are counted.
const MOST_BYTES_PER_CHARACTER = 4

--[[
	Checks the arguments of a message on a client remote. The server checks
	every message it gets, and the client checks before it sends, so the
	game's own client never sends a message that fails.
]]
local Module = {}

local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function fitsText(arg: Arg, value: string): boolean
	local maxLength = arg.MaxLength
	if maxLength == nil or #value > MOST_BYTES_PER_CHARACTER * maxLength then
		return false
	end
	-- utf8.len gives nil for text that is not valid UTF-8.
	local length = utf8.len(value)
	return length ~= nil and length <= maxLength
end

local function fitsNumber(arg: Arg, value: number): boolean
	if not isFinite(value) or (arg.IsWhole and value % 1 ~= 0) then
		return false
	end
	local min, max = arg.Min, arg.Max
	return (min == nil or value >= min) and (max == nil or value <= max)
end

local function fitsKind(arg: Arg, kind: Kind, value: unknown): boolean
	if kind == "string" then
		return typeof(value) == "string" and fitsText(arg, value)
	elseif kind == "number" then
		return typeof(value) == "number" and fitsNumber(arg, value)
	elseif kind == "boolean" then
		return typeof(value) == "boolean"
	elseif kind == "Vector3" then
		return typeof(value) == "Vector3"
			and isFinite(value.X)
			and isFinite(value.Y)
			and isFinite(value.Z)
	else
		return exhaustiveMatch(kind)
	end
end

local function fitsArg(arg: Arg, value: unknown): boolean
	if value == nil then
		return arg.IsOptional
	end
	for _, kind: Kind in arg.Kinds do
		if fitsKind(arg, kind, value) then
			return true
		end
	end
	return false
end

--[[
	Says whether the arguments are exactly the remote's: no more of them, each
	of its listed kind and size, and none missing unless it is optional.
]]
function Module.matches(remote: Remote, ...: unknown): boolean
	local args = remote.Args
	if select("#", ...) > #args then
		return false
	end
	for index, arg in args do
		if not fitsArg(arg, (select(index, ...))) then
			return false
		end
	end
	return true
end

return Module
