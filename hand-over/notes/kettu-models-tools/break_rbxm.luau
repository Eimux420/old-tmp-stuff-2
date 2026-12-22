-- Throwaway: breaks the saved parts in many ways and looks whether check_rbxm.luau notices.
-- Run it in a copy of the repo's assets/models with the same path: lune run break_rbxm.luau
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local R, KEEP = "assets/models/rbxm/", "good/"
local NEW = roblox.CFrame.new

if not fs.isDir(KEEP) then
	fs.writeDir(KEEP)
	for _, f in fs.readDir(R) do
		fs.writeFile(KEEP .. f, fs.readFile(R .. f))
	end
end

local function all(model: any, class: string): { any }
	local found = {}
	for _, thing in model:GetDescendants() do
		if thing.ClassName == class then
			table.insert(found, thing)
		end
	end
	return found
end

local CASES: { { any } } = {
	{ "GOOD saved again without a change", "door_l", function() end },
	{ "the tyre holds the bolts", "wheel_steel", function(m)
		local rim, tyre = m:FindFirstChild("Rim"), m:FindFirstChild("Tyre")
		local turn = tyre.CFrame:Inverse() * rim.CFrame
		for _, a in rim:GetChildren() do
			if a.ClassName == "Attachment" then
				a.CFrame = turn * a.CFrame
				a.Parent = tyre
			elseif a.ClassName == "WeldConstraint" then
				a.Part0, a.Part1, a.Name, a.Parent = tyre, rim, "RimWeld", tyre
			end
		end
		m:SetAttribute("Hold", m:GetAttribute("Hold") * rim.CFrame:Inverse() * tyre.CFrame)
		m.PrimaryPart = tyre
	end },
	{ "glass that isn't clear", "door_l", function(m) m:FindFirstChild("Glass").Transparency = 0 end },
	{ "glass of another colour", "door_r", function(m) m:FindFirstChild("Glass").Color = roblox.Color3.new(1, 0, 0) end },
	{ "glass of the material Glass", "door_l", function(m) m:FindFirstChild("Glass").Material = roblox.Enum.Material.Glass end },
	{ "white paint", "door_l", function(m) m:FindFirstChild("Door").Color = roblox.Color3.new(1, 1, 1) end },
	{ "paint that doesn't show", "door_l", function(m) all(m, "SurfaceAppearance")[1].AlphaMode = roblox.Enum.AlphaMode.Transparency end },
	{ "a weld that holds one mesh twice", "door_l", function(m)
		local weld = all(m, "WeldConstraint")[1]
		weld.Part1, weld.Name = m:FindFirstChild("Door"), "DoorWeld"
	end },
	{ "no weld at all", "door_r", function(m) all(m, "WeldConstraint")[1]:Destroy() end },
	{ "a script in the file", "battery_std", function(m) roblox.Instance.new("Script").Parent = m end },
	{ "a loose block in the file", "battery_std", function(m) roblox.Instance.new("Part").Parent = m end },
	{ "no PrimaryPart", "door_l", function(m)
		local bare = roblox.Instance.new("Model")
		bare.Name = m.Name
		bare:SetAttribute("Hold", m:GetAttribute("Hold"))
		for _, thing in m:GetChildren() do
			thing.Parent = bare
		end
		return bare
	end },
	{ "a mesh with another name", "door_l", function(m)
		m:FindFirstChild("Glass").Name = "Window"
		all(m, "WeldConstraint")[1].Name = "WindowWeld"
	end },
	{ "nothing collides", "door_l", function(m) for _, p in all(m, "MeshPart") do p.CanCollide = false end end },
	{ "no shadow", "wheel_steel", function(m) m:FindFirstChild("Tyre").CastShadow = false end },
	{ "anchored", "carb_single", function(m) all(m, "MeshPart")[1].Anchored = true end },
	{ "a battery nobody can see", "battery_std", function(m) m:FindFirstChild("Battery").Transparency = 1 end },
	{ "a black battery", "battery_std", function(m) m:FindFirstChild("Battery").Color = roblox.Color3.new(0, 0, 0) end },
	{ "a bolt is gone", "bonnet_steel", function(m) m.PrimaryPart:FindFirstChild("Bolt3"):Destroy() end },
	{ "a bolt too many", "bonnet_steel", function(m)
		local more = roblox.Instance.new("Attachment")
		more.Name, more.Parent = "Bolt5", m.PrimaryPart
	end },
	{ "Mount 0.01 too high", "carb_single", function(m)
		local mount = m.PrimaryPart:FindFirstChild("Mount")
		mount.CFrame = mount.CFrame * NEW(0, 0.01, 0)
	end },
	{ "held 0.1 further away", "door_l", function(m) m:SetAttribute("Hold", NEW(0, 0, -0.1) * m:GetAttribute("Hold")) end },
	{ "no Hold", "door_l", function(m) m:SetAttribute("Hold", nil) end },
}

local missed, broken = 0, 0
for _, case in CASES do
	local title, name, change = case[1], case[2], case[3]
	local model = roblox.deserializeModel(fs.readFile(`{KEEP}{name}.rbxm`))[1]
	model = change(model) or model
	fs.writeFile(`{R}{name}.rbxm`, roblox.serializeModel({ model }))
	local out = process.exec(process.args[1], { "run", "assets/models/scripts/check_rbxm.luau" })
	fs.writeFile(`{R}{name}.rbxm`, fs.readFile(`{KEEP}{name}.rbxm`))
	local good = string.sub(title, 1, 4) == "GOOD"
	broken += if good then 0 else 1
	local seen = (out.code == 0) == good
	missed += if seen then 0 else 1
	local first = string.match(out.stdout, "NO [^\n]*") or string.match(out.stderr, "[^\n]*") or string.gsub(out.stdout, "\n", "")
	print(`{if not seen then "MISSED" elseif good then "FINE  " else "FOUND "} {title}: {string.sub(first, 1, 110)}`)
end
print(`{broken} broken copies, missed {missed}`)
