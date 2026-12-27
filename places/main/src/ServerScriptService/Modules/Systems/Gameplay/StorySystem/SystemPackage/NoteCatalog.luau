--!strict

--[[
	Halvor's notes of Phase 1, in their order (file 07, halvors-notes). Notes 6 to 9
	of file 03 wait for Phase 2.

	The ids of notes and facts are stored in saved farms, so they stay as they are
	once a farm has saved them.
]]

-- Where a note hangs: where the player looks next.
export type Place = "HouseDoor" | "BarnWall" | "JobBoard"

export type Note = {
	Id: string,
	Place: Place,
	-- What Halvor wrote, line by line
	Lines: { string },
	-- The line on the screen. With more than one fact it counts along, such as
	-- "Wheels 2 of 4".
	Goal: string?,
	-- What has to be true before the next note comes. The last note has none.
	Facts: { string },
}

local Module = {}

-- A slot of the Kettu is a fact under its own id: its part is in and tight.
Module.Stove = "stove"
Module.Food = "food"
Module.Letters = "letters"
Module.Motor = "motor"

-- The fact that somebody bought a part of this type.
function Module.bought(partType: string): string
	return `bought_{partType}`
end

Module.Notes = {
	{
		Id = "stove",
		Place = "HouseDoor",
		Lines = {
			"Light the stove and eat. There is bread in your bag.",
			"The Kettu is the orange car in the barn.",
		},
		Goal = "Light the stove",
		Facts = { Module.Stove },
	},
	{
		Id = "wheels",
		Place = "BarnWall",
		Lines = { "Eat some bread first.", "Then start with the wheels." },
		Goal = "Wheels",
		Facts = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" },
	},
	{
		Id = "shop",
		Place = "BarnWall",
		Lines = { "You need food and a battery. Mirja's shop, in the village." },
		Goal = "Food and battery",
		Facts = { Module.Food, Module.bought("battery_std") },
	},
	{
		Id = "letters",
		Place = "JobBoard",
		Lines = { "Mirja has work on her board. Take something small." },
		Goal = "Deliver the letters",
		Facts = { Module.Letters },
	},
	{
		Id = "parts",
		Place = "JobBoard",
		Lines = {
			"The engine lacks an oil pump and a gasket. Mirja has both.",
			"Mirja also pays for logs. Ask at her board.",
		},
		Goal = "Pump and gasket",
		Facts = { Module.bought("oilpump"), Module.bought("headgasket") },
	},
	{
		Id = "battery",
		Place = "BarnWall",
		Lines = {
			"The battery goes in the Kettu. Red to red.",
			"The driver's seat too. It is in the box SEATS.",
		},
		Goal = "Battery and seat",
		Facts = { "battery", "seat_d" },
	},
	{
		Id = "motor",
		Place = "BarnWall",
		Lines = { "The engine sleeps on its stand. Count what is missing." },
		Goal = "Open the box MOTOR",
		Facts = { Module.Motor },
	},
	{
		Id = "engine",
		Place = "BarnWall",
		Lines = {
			"Pistons, oil pump, oil pan. Then a new gasket and the head.",
			"The camshaft goes in before the gasket.",
		},
		Goal = "Engine",
		Facts = { "pistons", "cam", "oilpump", "oilpan", "gasket", "head" },
	},
	{
		Id = "supper",
		Place = "HouseDoor",
		Lines = { "That is a good day's work.", "Go in and eat something warm." },
		Facts = {},
	},
} :: { Note }

const facts: { [string]: boolean? } = {}
for _, note in Module.Notes do
	for _, fact in note.Facts do
		facts[fact] = true
	end
end

--[[
	Whether some note asks for this. A farm saves no other facts.
]]
function Module.isFact(fact: string): boolean
	return facts[fact] == true
end

return Module
