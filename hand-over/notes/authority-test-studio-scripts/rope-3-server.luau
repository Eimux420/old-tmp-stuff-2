-- Server: reads what the guard did, then takes the tow car away and sits in the towed one.
local out = { "holds: " .. _G.readHolds() }
local a, b = _G.car.MassBlock, _G.towed.MassBlock
table.insert(out, string.format("mine %.0f %.1f %.0f, towed %.0f %.1f %.0f, apart %.0f", a.Position.X, a.Position.Y, a.Position.Z, b.Position.X, b.Position.Y, b.Position.Z, (a.Position - b.Position).Magnitude))
-- The tow car goes away: the player sits in it, so let them get out first and then take the car behind
local humanoid = game.Players:GetPlayers()[1].Character.Humanoid
humanoid.Sit = false task.wait(1)
_G.oldCar = _G.car
_G.car:Destroy()
task.wait(0.5)
table.insert(out, string.format("tow car gone: rope there %s, towed owner %s", tostring(_G.towed:FindFirstChild("TowRope", true) ~= nil), b.Anchored and "frozen" or tostring(b:GetNetworkOwner())))
_G.car = _G.towed
humanoid.Parent:PivotTo(_G.car:GetPivot() * CFrame.new(-8, 4, 0)) task.wait(0.5)
_G.car.DriverSeat:Sit(humanoid) task.wait(1)
table.insert(out, string.format("sits in the towed car: %s, owner %s", tostring(_G.car.DriverSeat.Occupant ~= nil), tostring(b:GetNetworkOwner())))
_G.from = b.Position
return table.concat(out, "\n")
