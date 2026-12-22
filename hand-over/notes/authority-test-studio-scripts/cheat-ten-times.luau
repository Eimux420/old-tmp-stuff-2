-- Server, after the client's half (cheat-ten-times-client.luau): watches ten cheats. The client starts one each time the attribute "Cheat" changes.
local RunService = game:GetService("RunService")
local character = game.Players:GetPlayers()[1].Character
local block = _G.car.MassBlock
local out, longest, furthest = {}, 0, 0
for try = 1, 10 do
	_G.M.sit(CFrame.new(230, 4.05, 300))
	local home = block.Position
	local moved, back, far, before = nil, nil, 0, block.Position
	character:SetAttribute("Cheat", try)
	local start = os.clock()
	while os.clock() - start < 3 do
		RunService.Heartbeat:Wait()
		local d = (block.Position - home).Magnitude
		far = math.max(far, d)
		if d > 1 and not moved then moved = os.clock() end
		if moved and not back and block:GetNetworkOwner() == nil then back = os.clock() end
		before = block.Position
	end
	local gained = (block.Position - home).Magnitude
	local took = if moved and back then back - moved else 99
	longest, furthest = math.max(longest, took), math.max(furthest, gained)
	table.insert(out, string.format("%d: put back %.2f s after its first move, at most %.0f studs away, ends %.0f studs further", try, took, far, gained))
end
return string.format("longest %.2f s, most gained %.0f studs\n%s", longest, furthest, table.concat(out, "\n"))
