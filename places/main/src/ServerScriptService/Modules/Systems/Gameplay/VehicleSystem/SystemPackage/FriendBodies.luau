--!strict

const Players = game:GetService("Players")

const CarHull = require("./CarHull")

const FOLDER_NAME = "ThroughFriends"

--[[
	Friends on foot beside the car that this player drives. Each body is moved by
	its own player's device, so here nothing could stop it, and it would shove the
	car along, however hard the brakes hold.

	So on the driver's device they go through the car. On their own device it is
	still a wall for them, and that is the device that says where they stand.
]]
local Module = {}
Module.__index = Module

export type FriendBodies = typeof(setmetatable(
	{} :: {
		_Hulls: { BasePart },
		_Folders: { [Model]: Folder? },
		_Connections: { RBXScriptConnection },
	},
	Module
))

-- For the device of the car's driver
function Module.new(car: Model): FriendBodies
	local self: FriendBodies = setmetatable({
		_Hulls = CarHull.find(car),
		_Folders = {},
		_Connections = {},
	}, Module)

	local function watch(player: Player)
		if player == Players.LocalPlayer then
			return
		end
		if player.Character then
			self:Add(player.Character)
		end
		table.insert(
			self._Connections,
			player.CharacterAdded:Connect(function(character: Model)
				self:Add(character)
			end)
		)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	table.insert(self._Connections, Players.PlayerAdded:Connect(watch))
	return self
end

function Module.Add(self: FriendBodies, character: Model)
	if self._Folders[character] then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	self._Folders[character] = folder
	local function take(item: Instance)
		if item:IsA("BasePart") then
			CarHull.letThrough(self._Hulls, item, folder)
		end
	end
	for _, item in character:GetDescendants() do
		take(item)
	end
	folder.Parent = character
	table.insert(self._Connections, character.DescendantAdded:Connect(take))
	table.insert(
		self._Connections,
		character.Destroying:Connect(function()
			self._Folders[character] = nil
		end)
	)
end

-- Once this player no longer drives the car
function Module.Destroy(self: FriendBodies)
	for _, connection in self._Connections do
		connection:Disconnect()
	end
	for _, folder in self._Folders :: { [Model]: Folder } do
		folder:Destroy()
	end
	table.clear(self._Folders)
end

return Module
