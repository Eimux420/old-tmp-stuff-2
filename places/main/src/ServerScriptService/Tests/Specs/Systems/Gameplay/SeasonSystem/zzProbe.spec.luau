--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const it = JestGlobals.it

const Lighting = game:GetService("Lighting")
const Players = game:GetService("Players")

local function say(...: any)
	print("[probe]", ...)
end

local function timed(name: string, step: () -> ())
	local from = os.clock()
	local ok, problem = pcall(step :: () -> any)
	say(name, string.format("%.2f ms", (os.clock() - from) * 1000), if ok then "" else problem)
end

-- Columns of 5 x 5 cells, each with full voxels up to a height of 5000 and one
-- more voxel on top that is filled this far.
local function build(
	size: Vector3,
	corner: Vector3,
	fill: (number, number, number) -> (number, number, number)
)
	local solids, amounts, waters = {}, {}, {}
	for x = 1, size.X do
		solids[x], amounts[x], waters[x] = {}, {}, {}
		for y = 1, size.Y do
			solids[x][y], amounts[x][y], waters[x][y] = {}, {}, {}
			for z = 1, size.Z do
				local slot, amount, water = fill(x, y, z)
				solids[x][y][z] = slot
				amounts[x][y][z] = amount
				waters[x][y][z] = water
			end
		end
	end
	workspace.Terrain:WriteVoxelChannels(
		Region3.new(corner, corner + size * 4),
		4,
		{
			SolidMaterialIndex = solids,
			SolidOccupancy = amounts,
			LiquidOccupancy = waters,
		} :: any
	)
end

describe("probe", function()
	it("measures heights", function()
		local terrain = workspace.Terrain
		terrain:SetMaterialSlot(23, Enum.Material.Glacier, "", Color3.new(1, 1, 1))
		terrain:SetMaterialSlot(24, Enum.Material.Snow, "", Color3.new(1, 1, 1))
		const FILLS = { 0, 0.1, 0.25, 0.4, 0.5, 0.6, 0.75, 0.9, 1 }
		const CORNER = Vector3.new(6000, 4960, 6000)
		-- Ten full layers of 4 studs, from 4960 to 5000, and one layer on top
		build(Vector3.new(#FILLS * 8, 13, 8), CORNER, function(x: number, y: number)
			local fill = FILLS[math.ceil(x / 8)]
			local amount = if y <= 10 then 1 elseif y == 11 then fill else 0
			return if amount > 0 then 23 else 0, amount, 0
		end)
		-- A slope of 1 in 4, half in one slot and half in another
		build(Vector3.new(40, 13, 16), CORNER + Vector3.new(0, 0, 200), function(x, y, z)
			local height = x
			local bottom = (y - 1) * 4
			local amount = math.clamp((height - bottom) / 4, 0, 1)
			return if amount > 0 then (if z <= 8 then 23 else 24) else 0, amount, 0
		end)
		-- Water 5 layers deep over a floor
		build(Vector3.new(16, 13, 16), CORNER + Vector3.new(0, 0, 400), function(_, y)
			local isFloor = y <= 5
			return if isFloor then 23 else 0,
				if isFloor then 1 else 0,
				if y > 5 and y <= 10 then 1 else 0
		end)
		task.wait(1)
		local solid = RaycastParams.new()
		solid.IgnoreWater = true
		local wet = RaycastParams.new()
		local function look(x: number, z: number, params: RaycastParams): RaycastResult?
			return workspace:Raycast(Vector3.new(x, 5060, z), Vector3.new(0, -200, 0), params)
		end
		for index, fill in FILLS do
			local hit = look(6000 + (index - 1) * 32 + 16, 6016, solid)
			say("fill", fill, "gives", if hit then hit.Position.Y - 5000 else "nothing")
		end
		for x = 6010, 6150, 20 do
			local hit = look(x, 6216, solid)
			if hit then
				local wanted = (x - 6000) / 4 + 4960
				say("slope at", x, "wanted", wanted, "got", hit.Position.Y)
			end
		end
		local floor, top = look(6032, 6432, solid), look(6032, 6432, wet)
		say("under water", if floor then floor.Position.Y - 4980 else "nothing")
		say(
			"water",
			if top then top.Position.Y - 5000 else "nothing",
			if top then top.Material else ""
		)

		-- Which slot a ray's spot names, by how far under it is read
		for _, under in { 1, 2, 3, 4, 5 } do
			local right, all = 0, 0
			for x = 6010, 6150, 3 do
				for z = 6206, 6258, 3 do
					local hit = look(x, z, solid)
					if hit and math.abs(z - 6232) > 3 then
						local corner = ((hit.Position - Vector3.new(0, under, 0)) / 4):Floor() * 4
						local read = terrain:ReadVoxelChannels(
							Region3.new(corner, corner + Vector3.one * 4),
							4,
							{ "SolidMaterialIndex" }
						)
						all += 1
						if read.SolidMaterialIndex[1][1][1] == (if z < 6232 then 23 else 24) then
							right += 1
						end
					end
				end
			end
			say("read", under, "studs under a slope:", right, "of", all)
		end

		-- A slot restyled after its collision was built
		terrain:SetMaterialSlot(23, Enum.Material.Asphalt, "", Color3.new(0, 0, 0))
		local hit = look(6016, 6016, solid)
		say("restyled, at once", if hit then hit.Material else "nothing")
		task.wait(0.5)
		hit = look(6016, 6016, solid)
		say("restyled, later", if hit then hit.Material else "nothing")
		terrain:Clear()
	end)

	it("finds the sun", function()
		local before = { Lighting.ClockTime, Lighting.GeographicLatitude }
		for _, sample in
			{ { 12, 23.5 }, { 12, 0 }, { 12, 60 }, { 9, 23.5 }, { 15, 40 }, { 9, -20 } }
		do
			Lighting.ClockTime, Lighting.GeographicLatitude = sample[1], sample[2]
			say("sun at", sample[1], sample[2], Lighting:GetSunDirection())
		end
		Lighting.ClockTime, Lighting.GeographicLatitude = before[1], before[2]
	end)

	it("makes people", function()
		timed("one R15 body", function()
			local body = Players:CreateHumanoidModelFromDescription(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R15
			)
			local parts, all = 0, 0
			for _, thing in body:GetDescendants() do
				all += 1
				if thing:IsA("BasePart") then
					parts += 1
				end
			end
			say("body", body.PrimaryPart, parts, "parts", all, "things")
			body:Destroy()
		end)
	end)
end)
