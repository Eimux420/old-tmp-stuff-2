--!strict

export type Lane = {
	Name: string,
	Material: Enum.Material,
	-- Studs along x
	From: number,
	To: number,
}

--[[
	Where everything on the driving test ground is, in studs. The lanes run
	along z, and packed snow lies all around them.
]]
local Module = {}

-- The height of the ground. Terrain thinner than 64 studs can vanish on a
-- player's device while the world streams in.
Module.Top = 4
Module.Bottom = -60

Module.From = Vector2.new(176, -900)
Module.To = Vector2.new(1000, 900)

-- How far the lanes run to both sides of z = 0
Module.LaneReach = 750

Module.Lanes = {
	{ Name = "Dry asphalt", Material = Enum.Material.Asphalt, From = 200, To = 260 },
	{ Name = "Packed snow", Material = Enum.Material.Glacier, From = 280, To = 340 },
	{ Name = "Fresh snow", Material = Enum.Material.Snow, From = 360, To = 420 },
	{ Name = "Slush", Material = Enum.Material.Mud, From = 440, To = 500 },
	{ Name = "Ice", Material = Enum.Material.Ice, From = 520, To = 580 },
} :: { Lane }

Module.IcePad = { From = Vector2.new(640, -320), To = Vector2.new(980, 320) }

-- A round hill of packed snow. Its steepest part climbs 19%.
Module.Hill = { Middle = Vector2.new(810, 500), Radius = 100, Height = 12 }

-- A jump of packed snow, driven towards -z
Module.Jump = { Middle = Vector2.new(690, 560), Size = Vector3.new(40, 5, 32) }

-- Where the test car waits, on the asphalt lane with its nose towards -z
Module.CarStart = CFrame.new(230, Module.Top, 0)
-- The van stands to its right, with room for a player between them.
Module.VanStart = CFrame.new(247, Module.Top, 0)

--[[
	The way the road goes at a place on the ground, or nil where there is no
	road.
]]
function Module.getRoad(position: Vector3): Vector3?
	if math.abs(position.Z) > Module.LaneReach then
		return nil
	end
	for _, lane in Module.Lanes do
		if position.X >= lane.From and position.X <= lane.To then
			return Vector3.zAxis
		end
	end
	return nil
end

return Module
