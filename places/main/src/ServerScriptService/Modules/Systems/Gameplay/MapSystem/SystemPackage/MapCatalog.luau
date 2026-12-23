--!strict

-- A piece of road with a name of its own. The server will keep the snow on
-- each piece apart (file 03, section 2.3).
export type Piece = {
	-- As in file 03: V1 is a village street, W1 the first piece west of the
	-- village, and F1 the lane of farm 1
	Id: string,
	Name: string,
	-- What it is made of, by its id in GroundCatalog
	Ground: string,
	Width: number,
	-- Where on its road it ends, in studs from the start. The last piece of a
	-- road goes on to its end.
	Until: number?,
}

export type Road = {
	Id: string,
	Points: { Vector2 },
	Pieces: { Piece },
}

-- A flat piece of land for one farm
export type Plot = {
	Id: string,
	-- The old family name on its gate
	Name: string,
	Middle: Vector2,
	Size: Vector2,
	-- The road from the loop through its gate, up to the yard
	Lane: string,
	-- The cleared ground in the middle of it
	Yard: Vector2,
	-- How high its ground lies
	Height: number,
}

--[[
	Where everything on the map of Frostvik is (file 03, section 2). A place is
	a Vector2 with the X and the Z of the world: x goes east and y south.

	So far it has the village street, the loop road west to the lane of farm 2,
	and the farms 1 and 2.
]]
local Module = {}

-- Turns the numbers of file 03, which count north and east, into a place. The
-- village lies north of the old test grounds, further than you can see.
local function at(east: number, north: number): Vector2
	return Vector2.new(east - 4000, -north - 2000)
end

-- How high the village street lies
Module.VillageHeight = 6
Module.Village = { Middle = at(4000, 900), Size = Vector2.new(760, 330) }

-- Studs of road from the start of the loop road to the middle of the village.
-- File 03 counts its pieces from there.
Module.VillageAlong = 350

Module.Roads = {
	{
		Id = "Loop",
		Points = {
			at(4350, 905),
			at(4000, 900),
			at(3650, 905),
			at(3300, 935),
			at(2950, 900),
			at(2600, 865),
			at(2200, 905),
			at(1800, 960),
			at(1450, 1080),
			at(1180, 1300),
			at(960, 1560),
			at(810, 1880),
			at(735, 2230),
			at(710, 2600),
			at(725, 2950),
			at(760, 3300),
			at(850, 3640),
			at(965, 3930),
			at(1090, 4180),
			at(1230, 4400),
		},
		Pieces = {
			{
				Id = "V1",
				Name = "Village Street",
				Ground = "VillageStreet",
				Width = 30,
				Until = 700,
			},
			{ Id = "W1", Name = "Loop Road", Ground = "LoopRoad", Width = 30, Until = 1315 },
			{ Id = "W2", Name = "Loop Road", Ground = "LoopRoad", Width = 30, Until = 2280 },
			{ Id = "W3", Name = "Loop Road", Ground = "LoopRoad", Width = 30, Until = 3245 },
			{ Id = "W4", Name = "Loop Road", Ground = "LoopRoad", Width = 30, Until = 4210 },
			{ Id = "W5", Name = "Loop Road", Ground = "LoopRoad", Width = 30, Until = 5175 },
			{ Id = "W6", Name = "Loop Road", Ground = "LoopRoad", Width = 30, Until = 6140 },
			{ Id = "W7", Name = "Loop Road", Ground = "LoopRoad", Width = 30 },
		},
	},
	{
		Id = "F1",
		Points = {
			at(717, 2841),
			at(800, 2830),
			at(920, 2802),
			at(1040, 2790),
			at(1110, 2790),
		},
		Pieces = { { Id = "F1", Name = "Koivuranta Lane", Ground = "Lane", Width = 18 } },
	},
	{
		Id = "F2",
		Points = {
			at(1042, 4090),
			at(960, 4096),
			at(840, 4130),
			at(740, 4144),
			at(650, 4140),
			at(580, 4140),
		},
		Pieces = { { Id = "F2", Name = "Granlund Lane", Ground = "Lane", Width = 18 } },
	},
} :: { Road }

Module.Plots = {
	{
		Id = "Farm1",
		Name = "Koivuranta",
		Middle = at(1190, 2790),
		Size = Vector2.new(300, 260),
		Lane = "F1",
		Yard = Vector2.new(170, 130),
		Height = 7,
	},
	{
		Id = "Farm2",
		Name = "Granlund",
		Middle = at(500, 4140),
		Size = Vector2.new(300, 260),
		Lane = "F2",
		Yard = Vector2.new(170, 130),
		Height = 9,
	},
} :: { Plot }

-- Where a moose crosses, in studs along its road. A yellow sign warns of it on both
-- sides. It is halfway between two pairs of marker poles, and no tree stands in the
-- way. File 03 wants eight of them on the whole loop road.
Module.MooseCrossings = {
	{ Road = "Loop", Along = 2400 },
} :: { { Road: string, Along: number } }

-- A side road that nobody has ploughed yet. Side 1 is to the right for somebody whose
-- way along the road grows, and -1 to the left.
export type ClosedRoad = { Name: string, Road: string, Along: number, Side: number }

-- Each stands halfway between two pairs of marker poles, next to where file 03
-- (section 2.2) wants the road.
Module.ClosedRoads = {
	{ Name = "BogTrack", Road = "Loop", Along = 1000, Side = 1 },
	{ Name = "ScrapyardLane", Road = "Loop", Along = 3100, Side = -1 },
	{ Name = "SandvikLane", Road = "Loop", Along = 3800, Side = -1 },
} :: { ClosedRoad }

export type Area = { Middle: Vector2, Radius: Vector2 }

-- Lake Valkea
Module.Lake = { Middle = at(4000, 3200), Radius = Vector2.new(2600, 1700) } :: Area
Module.Water = 0
Module.Ice = 1
Module.Bog = { Middle = at(1650, 1750), Radius = Vector2.new(350, 300) } :: Area
-- Where no forest grows
Module.Fields = {
	{ Middle = at(4000, 900), Radius = Vector2.new(520, 300) },
	{ Middle = at(2350, 800), Radius = Vector2.new(330, 190) },
	{ Middle = at(1190, 2790), Radius = Vector2.new(290, 260) },
	{ Middle = at(500, 4140), Radius = Vector2.new(220, 200) },
	{ Middle = at(560, 2300), Radius = Vector2.new(170, 260) },
} :: { Area }

return Module
