--!strict

--[[
	The settings that the developer can change while the game runs, on Roblox's
	page Experience configs, under the same names. A server uses the Default
	until it has read that page, and for a value there that is missing or wrong.
	Nothing needs to be on the page.
]]
export type LiveValue = {
	Default: boolean | number,
	-- For a number, the least and the most that a server takes from the page. A
	-- typing mistake there must not break the game.
	Least: number?,
	Most: number?,
	Meaning: string,
}

const LiveValues: { [string]: LiveValue } = {
	SaveWritesEnabled = {
		Default = true,
		Meaning = "false stops all writing of saves, for when an update harms them",
	},
	ColdPercent = {
		Default = 100,
		Least = 0,
		Most = 300,
		Meaning = "How fast a body gets cold: 100 is as planned, 50 is half as fast",
	},
	HungerPercent = {
		Default = 100,
		Least = 0,
		Most = 300,
		Meaning = "How fast a player gets hungry: 100 is as planned, 50 is half as fast",
	},
}

return LiveValues
