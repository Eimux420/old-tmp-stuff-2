-- Server, after server-setup.luau and the post "A car on a rope": finds the towed car and sits in mine.
local humanoid = game.Players:GetPlayers()[1].Character.Humanoid
for _, item in workspace:GetChildren() do
	if item.Name == "Kettu" and item ~= _G.car and item:FindFirstChild("TowRope", true) then _G.towed = item end
end
if not _G.towed then return "no towed car" end
_G.car.DriverSeat:Sit(humanoid)
task.wait(1.5)
_G.readHolds()
local a, b = _G.car.MassBlock, _G.towed.MassBlock
_G.pair = {}
local start = os.clock()
_G.pairStart = start
_G.pairLink = game:GetService("RunService").Heartbeat:Connect(function()
	if not b.Parent then return end
	table.insert(_G.pair, { os.clock() - start, a.Position, b.Position, a.Anchored and "-" or (a:GetNetworkOwner() and "player" or "server"), b.Anchored and "-" or (b:GetNetworkOwner() and "player" or "server") })
end)
return string.format("mine at %.0f, %.1f, %.0f; towed at %.0f, %.1f, %.0f; owners %s %s", a.Position.X, a.Position.Y, a.Position.Z, b.Position.X, b.Position.Y, b.Position.Z, tostring(a:GetNetworkOwner()), tostring(b:GetNetworkOwner()))
