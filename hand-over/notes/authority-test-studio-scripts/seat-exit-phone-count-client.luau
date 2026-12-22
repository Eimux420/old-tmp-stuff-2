-- Run it after the server has put the player at the wheel. End with StopSimulationAsync() in Edit.
-- Client, sitting at the wheel. Counts what the screen draws at the picture quality of a Galaxy A06.
local sim, Stats = game:GetService("StudioDeviceSimulatorService"), game:GetService("Stats")
local input = game:GetService("UserInputService"):CreateVirtualInput()
local car = workspace.Kettu
local out = {}
local function getState()
	local values = sim:GetSimulatorStateAsync("Performance").Values
	return `graphics {values["graphics-mode"]}, in Play {values["graphics-play-quality"]}, level {settings().Rendering.QualityLevel.Name}`
end
local function read(label)
	local most = { 0, 0, 0, 0 }
	local start, frames = os.clock(), 0
	while os.clock() - start < 2 do
		game:GetService("RunService").PreRender:Wait()
		frames += 1
		for index, name in { "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "ShadowsTriangleCount" } do
			most[index] = math.max(most[index], (Stats :: any)[name])
		end
	end
	table.insert(out, string.format("%s: at most %d draw calls and %d triangles, shadows %d and %d, %.0f frames a second; %s", label, most[1], most[2], most[3], most[4], frames / 2, getState()))
end
table.insert(out, "before: " .. getState())
sim:SetDeviceAsync("samsung_galaxy_a06")
task.wait(4)
table.insert(out, `view {workspace.CurrentCamera.ViewportSize}, touch {game.UserInputService.TouchEnabled}`)
for _, place in { Vector3.new(310, 4.1, 700), Vector3.new(230, 4.1, 100) } do
	car:PivotTo(CFrame.new(place))
	car.MassBlock.AssemblyLinearVelocity = Vector3.zero
	task.wait(2)
	read(`driver's view at x {place.X}, z {place.Z}`)
	input:SendKey(true, Enum.KeyCode.V) task.wait(0.1) input:SendKey(false, Enum.KeyCode.V)
	task.wait(1.5)
	read(`other view at x {place.X}, z {place.Z}`)
	input:SendKey(true, Enum.KeyCode.V) task.wait(0.1) input:SendKey(false, Enum.KeyCode.V)
	task.wait(1)
end
return table.concat(out, "\n")
