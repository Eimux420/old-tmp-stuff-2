-- Client, right after 2: turns the camera, so the board's prompt shows. Then
-- press E with user_keyboard_input and wait about 9 seconds.
task.wait(0.7)
local camera = workspace.CurrentCamera
camera.CFrame = CFrame.lookAt(camera.CFrame.Position, Vector3.new(-47.5, 4, -55.5))
task.wait(0.8)
return "press E now"
