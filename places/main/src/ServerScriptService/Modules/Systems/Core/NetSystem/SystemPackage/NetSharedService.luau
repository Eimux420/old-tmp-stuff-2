--!strict

const NetTypes = require("./NetTypes")

type Remote = NetTypes.Remote

local Module = {}
Module.__index = Module

local remotes: { Remote }? = nil
const byName: { [string]: Remote? } = {}

--[[
	Sets the game's list of remotes. A setup calls this in Init, before Net's
	services read it.
]]
function Module:Configure(list: { Remote })
	remotes = list
	table.clear(byName)
	for _, remote in list do
		byName[remote.Name] = remote
	end
end

function Module:GetRemotes(): { Remote }
	assert(remotes, "NetSharedService:Configure was not called during Init")
	return remotes
end

function Module:GetRemote(name: string): Remote?
	assert(remotes, "NetSharedService:Configure was not called during Init")
	return byName[name]
end

return Module
