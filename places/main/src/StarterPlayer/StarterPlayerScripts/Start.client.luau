--!strict

const ModuleLoader = require("@game/ReplicatedStorage/Packages/ModuleLoader")

-- Systems are found by their LOAD_MODULE tag, and the loader reads tags only with this setting on.
-- The client loads its systems once the server's have all loaded, so every
-- server handler is set before this client's first message arrives.
ModuleLoader.ChangeSettings({ USE_COLLECTION_SERVICE = true, WAIT_FOR_SERVER = true })
ModuleLoader.Start()
