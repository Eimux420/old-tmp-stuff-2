--!strict

-- A relay entry is a user id (f64) and a target (3 x f32).
const RELAY_ENTRY_SIZE = 20

const SprayTypes = require("./SprayTypes")
type RelayEntry = SprayTypes.RelayEntry

local Module = {}

-- Client to server: a boolean, true on press and false on release.
Module.SetSpraying = script.SetSpraying :: RemoteEvent
-- Client to server: the Vector3 the player aims at, while spraying.
Module.SprayAim = script.SprayAim :: UnreliableRemoteEvent
-- Server to client: a relay buffer with every active sprayer's stream end.
Module.SprayRelay = script.SprayRelay :: UnreliableRemoteEvent

function Module.encodeRelay(entries: { RelayEntry }): buffer
	local data = buffer.create(#entries * RELAY_ENTRY_SIZE)
	for index, entry in entries do
		local offset = (index - 1) * RELAY_ENTRY_SIZE
		buffer.writef64(data, offset, entry.UserId)
		buffer.writef32(data, offset + 8, entry.Target.X)
		buffer.writef32(data, offset + 12, entry.Target.Y)
		buffer.writef32(data, offset + 16, entry.Target.Z)
	end
	return data
end

function Module.decodeRelay(data: buffer): { RelayEntry }
	local entries = {}
	for offset = 0, buffer.len(data) - RELAY_ENTRY_SIZE, RELAY_ENTRY_SIZE do
		table.insert(entries, {
			UserId = buffer.readf64(data, offset),
			Target = Vector3.new(
				buffer.readf32(data, offset + 8),
				buffer.readf32(data, offset + 12),
				buffer.readf32(data, offset + 16)
			),
		})
	end
	return entries
end

return Module
