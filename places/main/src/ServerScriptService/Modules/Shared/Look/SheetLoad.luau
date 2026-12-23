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
	const label = Instance.new("ImageLabel")
	label.Image = Sheet.Image
	while not isLoaded() do
		-- With only its id Roblox doesn't know that it is a picture, and fails.
		ContentProvider:PreloadAsync({ label }, function(_, status: Enum.AssetFetchStatus)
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
	The BackgroundTransparency of something with one of its pictures: solid until
	the picture is there.
]]
function Module.plain(): number
	return if Module.isLoaded() then 1 else 0
end

--[[
	Calls this once the picture is there, which can be at once.
]]
function Module.whenLoaded(callback: () -> ())
	Vide.root(function(destroy)
		-- In Studio Vide runs every effect twice, to find those that can't take it.
		local isCalled = false
		Vide.effect(function()
			if Module.isLoaded() and not isCalled then
				isCalled = true
				-- Outside this scope, so that what it builds stays.
				task.defer(destroy)
				task.defer(callback)
			end
		end)
	end)
end

return Module
