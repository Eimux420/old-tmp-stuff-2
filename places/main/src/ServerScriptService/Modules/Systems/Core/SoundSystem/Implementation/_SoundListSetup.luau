--!strict

const SoundClientService = require("../SystemPackage/SoundClientService")
const SoundList = require("./SoundList")

--[[
	Gives the player of the sounds this game's list.
]]
local Module = {}

function Module:Init()
	SoundClientService:Configure(SoundList.Sounds)
end

return Module
