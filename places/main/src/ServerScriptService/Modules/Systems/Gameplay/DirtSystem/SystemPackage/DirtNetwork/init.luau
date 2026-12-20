--!strict

local Module = {}

-- Client to server, no arguments: send me every vehicle's layout and dirt.
Module.RequestDirt = script.RequestDirt :: RemoteEvent
-- Server to client: a DirtCodec layout buffer (or nil when the layout hasn't
-- changed), then a DirtCodec state buffer.
Module.DirtSnapshot = script.DirtSnapshot :: RemoteEvent
-- Server to client: a DirtCodec changes buffer.
Module.DirtChanges = script.DirtChanges :: RemoteEvent

return Module
