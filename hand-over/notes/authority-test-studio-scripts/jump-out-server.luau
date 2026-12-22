-- Server: 40 cheats that move the car 400 studs and get out at once.
local character = game.Players:GetPlayers()[1].Character
local block, seat = _G.car.MassBlock, _G.car.DriverSeat
local home = Vector3.new(230, 5.8, 300)
local out, won, late = {}, 0, 0
for try = 1, 40 do
	local wait = 0.05 + (try % 8) * 0.012
	_G.M.sit(CFrame.new(230, 4.05, 300))
	local rows, start = {}, os.clock()
	character:SetAttribute("JumpOut", try + wait)
	local far, farEmpty = 0, 0
	while os.clock() - start < 1.2 do
		game:GetService("RunService").Heartbeat:Wait()
		local d = (block.Position - home).Magnitude
		far = math.max(far, d)
		if not seat.Occupant then farEmpty = math.max(farEmpty, d) end
	end
	local last = (block.Position - home).Magnitude
	if farEmpty > 20 then late += 1 end
	if last > 20 then won += 1 table.insert(out, string.format("try %d, out after %.3f s: %.0f studs away at the end", try, wait, last)) end
end
return string.format("the cheat won %d of 40; the car was away with an empty seat %d times\n%s", won, late, table.concat(out, "\n"))
