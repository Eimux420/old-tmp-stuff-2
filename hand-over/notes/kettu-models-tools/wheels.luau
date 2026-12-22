--!nocheck
-- Throwaway: rolls the real wheel on the driving car's joint, once with the half turn in C0 and once in C1.
local fs, roblox, process, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/process"), require("@lune/serde")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local folder = process.args[1]
local wheel = roblox.deserializeModel(fs.readFile(folder .. "/rbxm/wheel_steel.rbxm"))[1]
local root = wheel.PrimaryPart
local mount = root:FindFirstChild("Mount").CFrame
local bolt = root:FindFirstChild("Bolt1").CFrame
local points = serde.decode("json", fs.readFile(folder .. "/upload/points.json"))
local HALF = CFrame.Angles(0, math.pi, 0)

-- What WheelRig.Update writes into Transform
local function transform(up, steer, turned)
	return CFrame.new(0, up, 0) * CFrame.Angles(0, -steer, 0) * CFrame.Angles(-turned, 0, 0)
end
-- How a Motor6D places its Part1, with Part0 at the car's zero point
local function placed(c0, c1, move) return c0 * move * c1:Inverse() end
local function far(a, b) return math.max((a.Position - b.Position).Magnitude, (a.LookVector - b.LookVector).Magnitude, (a.UpVector - b.UpVector).Magnitude) end

for _, way in { "C0", "C1" } do
	for _, slot in { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" } do
		local at = points.slots[slot].at or points.slots[slot]
		local place = CFrame.new(at[1], at[2], at[3])
		local isLeft = at[1] < 0
		local slotFrame = if isLeft then place * HALF else place
		local c0 = if way == "C0" then slotFrame else place
		local c1 = if way == "C1" and isLeft then mount * HALF else mount
		local rest = placed(c0, c1, transform(0, 0, 0))
		-- The piece of the tyre that is on top now, a little later. The front of the car is at minus z.
		local top = rest:PointToObjectSpace(at[2] and Vector3.new(at[1], at[2] + 1, at[3]))
		local later = placed(c0, c1, transform(0, 0, 0.1)) * top
		local outside = true
		for turned = 0, 6, 0.5 do
			for _, steer in { -0.6, 0, 0.6 } do
				local look = (placed(c0, c1, transform(0.1, steer, turned)) * bolt).LookVector
				outside = outside and look.X * at[1] > 0
			end
		end
		-- Steered to the right (above 0), a wheel's own forward way has to turn towards plus x.
		local steered = placed(c0, c1, transform(0, 0.3, 0))
		local forward = steered:VectorToWorldSpace(rest:VectorToObjectSpace(Vector3.new(0, 0, -1)))
		print(`half turn in {way} | {slot}: rolls {if later.Z < at[3] then "forward" else "BACKWARD"}, bolts {if outside then "outside" else "INSIDE"}, `
			.. `steers {if forward.X > 0 then "right" else "LEFT"}, off its slot at rest by {string.format("%.5f", far(rest, slotFrame * mount:Inverse()))}`)
	end
end
