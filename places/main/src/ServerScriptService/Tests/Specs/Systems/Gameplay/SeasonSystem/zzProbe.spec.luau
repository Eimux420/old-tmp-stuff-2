--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const it = JestGlobals.it

const Lighting = game:GetService("Lighting")

local function say(...: any)
	print("[probe]", ...)
end

local function grid(size: Vector3, value: any): any
	local all = table.create(size.X)
	for x = 1, size.X do
		all[x] = table.create(size.Y)
		for y = 1, size.Y do
			all[x][y] = table.create(size.Z, value)
		end
	end
	return all
end

local function timed(name: string, step: () -> ())
	local from = os.clock()
	local ok, problem = pcall(step :: () -> any)
	say(name, string.format("%.2f ms", (os.clock() - from) * 1000), if ok then "" else problem)
end

describe("probe", function()
	it("reads slots", function()
		local terrain = workspace.Terrain
		for index = 0, 24 do
			local ok, material, variant, colour = pcall(function()
				return (terrain :: any):GetMaterialSlot(index)
			end)
			say("slot", index, ok, material, variant, colour)
		end

		local params = RaycastParams.new()
		params.IgnoreWater = true
		local function look(name: string, x: number)
			local hit =
				workspace:Raycast(Vector3.new(x, 5100, 5008), Vector3.new(0, -200, 0), params)
			say(name, if hit then hit.Material else "nothing", if hit then hit.Position else "")
		end

		terrain:SetMaterialSlot(23, Enum.Material.Glacier, "", Color3.new(1, 1, 1))
		terrain:SetMaterialSlot(24, Enum.Material.Snow, "", Color3.new(1, 1, 1))
		local size = Vector3.new(8, 8, 8)
		for number = 0, 1 do
			local corner = Vector3.new(5000 + number * 64, 5000, 5000)
			local region = Region3.new(corner, corner + size * 4)
			terrain:WriteVoxelChannels(region, 4, {
				SolidMaterialIndex = grid(size, 23 + number),
				SolidOccupancy = grid(size, 1),
			})
		end
		look("ray, slot 23 as Glacier", 5016)
		look("ray, slot 24 as Snow", 5080)
		terrain:SetMaterialSlot(23, Enum.Material.Asphalt, "", Color3.new(1, 1, 1))
		terrain:SetMaterialSlot(24, Enum.Material.Mud, "", Color3.new(1, 1, 1))
		look("ray right after, slot 23 as Asphalt", 5016)
		look("ray right after, slot 24 as Mud", 5080)
		task.wait(0.5)
		look("ray later, slot 23 as Asphalt", 5016)
		look("ray later, slot 24 as Mud", 5080)

		local cell = Region3.new(Vector3.new(5016, 5028, 5008), Vector3.new(5020, 5032, 5012))
		local read = terrain:ReadVoxelChannels(cell, 4, { "SolidMaterialIndex", "SolidMaterial" })
		say("voxel", read.SolidMaterialIndex[1][1][1], read.SolidMaterial[1][1][1])
		local materials = terrain:ReadVoxels(cell, 4)
		say("ReadVoxels", materials[1][1][1])
		timed("1000 voxel reads", function()
			for _ = 1, 1000 do
				terrain:ReadVoxelChannels(cell, 4, { "SolidMaterialIndex" })
			end
		end)
		timed("1000 rays", function()
			for _ = 1, 1000 do
				workspace:Raycast(Vector3.new(5016, 5100, 5008), Vector3.new(0, -200, 0), params)
			end
		end)
		timed("22 slots restyled", function()
			for index = 23, 44 do
				terrain:SetMaterialSlot(index, Enum.Material.Mud, "", Color3.new(1, 1, 1))
			end
		end)

		-- Water under ice, and what lies above a half filled voxel
		local corner = Vector3.new(5200, 5000, 5000)
		terrain:WriteVoxelChannels(Region3.new(corner, corner + size * 4), 4, {
			SolidMaterialIndex = grid(size, 0),
			SolidOccupancy = grid(size, 0),
			LiquidOccupancy = grid(size, 1),
		})
		look("ray through water, IgnoreWater", 5216)
		params.IgnoreWater = false
		look("ray on water", 5216)
		terrain:Clear()
	end)

	it("builds ground", function()
		local terrain = workspace.Terrain
		timed("FillBlock 1200 x 64 x 2400", function()
			terrain:FillBlock(
				CFrame.new(-9000, -32, 0),
				Vector3.new(1200, 64, 2400),
				Enum.Material.Snow
			)
		end)
		local size = Vector3.new(64, 16, 64)
		local index, solid = grid(size, 23), grid(size, 1)
		timed("one write of 256 x 64 x 256", function()
			local corner = Vector3.new(-12000, -64, 0)
			terrain:WriteVoxelChannels(Region3.new(corner, corner + size * 4), 4, {
				SolidMaterialIndex = index,
				SolidOccupancy = solid,
			})
		end)
		timed("Clear", function()
			terrain:Clear()
		end)
	end, 60000)

	it("moves ice", function()
		local ice = Instance.new("Folder")
		local parts: { Part } = {}
		timed("make 1800 parts", function()
			for index = 1, 1800 do
				local part = Instance.new("Part")
				part.Anchored = true
				part.Size = Vector3.new(40, 1, 40)
				part.CFrame = CFrame.new(index % 30 * 40, 6000, index // 30 * 40)
				part.Parent = ice
				parts[index] = part
			end
		end)
		for round = 1, 3 do
			timed(`folder in, {round}`, function()
				ice.Parent = workspace
			end)
			task.wait(0.2)
			timed(`folder out, {round}`, function()
				ice.Parent = nil
			end)
			task.wait(0.2)
		end
		ice.Parent = workspace
		timed("one by one out", function()
			for _, part in parts do
				part.Parent = nil
			end
		end)
		timed("one by one in", function()
			for _, part in parts do
				part.Parent = ice
			end
		end)
		ice:Destroy()

		local model = Instance.new("Model")
		for index = 1, 600 do
			local part = Instance.new("Part")
			part.Anchored = true
			part.CFrame = CFrame.new(index, 6000, 0)
			part.Parent = model
		end
		model.Parent = workspace
		timed("PivotTo of 600 parts", function()
			model:PivotTo(CFrame.new(0, 0, 90000))
		end)
		model:Destroy()
	end, 60000)

	it("asks for the sun", function()
		local before = { Lighting.ClockTime, Lighting.GeographicLatitude }
		for _, latitude in { 0, 23.5, 41.7, 60, 66, 70, 75, 80, 85, 90, -66 } do
			Lighting.GeographicLatitude = latitude
			local line = {}
			for _, hour in { 0, 3, 5, 6, 9, 12, 15, 18, 21, 23 } do
				Lighting.ClockTime = hour
				local sun = Lighting:GetSunDirection()
				table.insert(line, string.format("%02d:%.0f", hour, math.deg(math.asin(sun.Y))))
			end
			say("sun height at latitude", latitude, table.concat(line, " "))
		end
		Lighting.ClockTime, Lighting.GeographicLatitude = before[1], before[2]
	end)

	it("reads the place", function()
		for _, name in
			{
				"StreamingEnabled",
				"StreamingMinRadius",
				"StreamingTargetRadius",
				"StreamOutBehavior",
				"StreamingIntegrityMode",
				"ModelStreamingBehavior",
				"ExpandedTerrain",
				"SmoothVoxelsUpgraded",
				"EnableSLIMAvatars",
				"GlobalWind",
			}
		do
			say(
				"Workspace",
				name,
				pcall(function()
					return (workspace :: any)[name]
				end)
			)
		end
		for _, name in { "Technology", "LightingStyle", "PrioritizeLightingQuality" } do
			say(
				"Lighting",
				name,
				pcall(function()
					return (Lighting :: any)[name]
				end)
			)
		end
		for _, name in { "Decoration", "GrassLength" } do
			say(
				"Terrain",
				name,
				pcall(function()
					local terrain = workspace.Terrain :: any
					terrain[name] = terrain[name]
					return terrain[name]
				end)
			)
		end
		for _, name in { "StreamingMinRadius", "StreamingTargetRadius" } do
			say(
				"write",
				name,
				pcall(function()
					local world = workspace :: any
					world[name] = world[name]
				end)
			)
		end
	end)
end)
