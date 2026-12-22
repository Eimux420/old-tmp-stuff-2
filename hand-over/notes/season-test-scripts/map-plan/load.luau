-- Loads the season system's own modules outside Studio.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

-- The folder of the repository, from the command line
local ROOT = process.args[1]
	.. "/places/main/src/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/"
local paths = {}
for _, folder in { "SystemPackage/", "Implementation/", "Implementation/_SeasonTest/" } do
	if fs.isDir(ROOT .. folder) then
		for _, name in fs.readDir(ROOT .. folder) do
			local short = name:match("^(.+)%.luau$")
			if short and short ~= "init" then
				paths[short] = ROOT .. folder .. name
			end
		end
	end
end

local loaded = {}
local attributes = {}
local world = {
	GetAttribute = function(_, name)
		return attributes[name]
	end,
	SetAttribute = function(_, name, value)
		attributes[name] = value
	end,
}
local function load(name, stands)
	if loaded[name] then
		return loaded[name].value
	end
	local text = "\n" .. fs.readFile(paths[name] or error(`no module {name}`))
	text = text:gsub("\nconst ", "\nlocal "):gsub("(\t)const ", "%1local ")
	local chunk = luau.load(luau.compile(text, { optimizationLevel = 2 }), {
		debugName = name,
		environment = setmetatable({
			workspace = world,
			Vector2 = roblox.Vector2,
			Vector3 = roblox.Vector3,
			CFrame = roblox.CFrame,
			Color3 = roblox.Color3,
			Enum = roblox.Enum,
			require = function(path)
				local short = path:match("([%w_]+)$")
				return stands and stands[short] or load(short, stands)
			end,
		}, { __index = getfenv and getfenv() or _G }),
		injectGlobals = true,
	})
	local value = chunk()
	loaded[name] = { value = value }
	return value
end

return { load = load, world = world, roblox = roblox }
