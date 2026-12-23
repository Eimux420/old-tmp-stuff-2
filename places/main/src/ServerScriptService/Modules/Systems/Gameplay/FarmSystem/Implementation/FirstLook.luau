--!strict

-- Which way a player looks when they come into the world. The server writes it on
-- the player, because the place where they start may not have reached their device.
return table.freeze({ Attribute = "FirstLook" })
