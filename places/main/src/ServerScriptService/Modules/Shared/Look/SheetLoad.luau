--!strict

const ContentProvider = game:GetService("ContentProvider")

const Sheet = require("./Sheet")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

--[[
	Whether the one picture is on this device yet. Until then the tape is plain, so
	that words never stand on nothing.
]]
local Module = {}

-- Seconds before it is asked for again when it did not come
const AGAIN = 5

const isLoaded = Vide.source(false)
local isAsked = false

local function load()
	while not isLoaded() do
		ContentProvider:PreloadAsync({ Sheet.Image }, function(_, status: Enum.AssetFetchStatus)
			if status == Enum.AssetFetchStatus.Success then
				isLoaded(true)
			end
		end)
		if not isLoaded() then
			task.wait(AGAIN)
		end
	end
end

--[[
	A Vide source, to read and not to write. The first one to ask starts the
	loading.
]]
function Module.isLoaded(): boolean
	if not isAsked then
		isAsked = true
		task.spawn(load)
	end
	return isLoaded()
end

--[[
	Calls this once the picture is there, which can be at once.
]]
function Module.whenLoaded(callback: () -> ())
	Vide.root(function(destroy)
		Vide.effect(function()
			if Module.isLoaded() then
				-- Outside this scope, so that what it builds stays.
				task.defer(destroy)
				task.defer(callback)
			end
		end)
	end)
end

return Module
