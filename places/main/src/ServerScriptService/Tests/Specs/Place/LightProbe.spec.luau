--!strict

const Lighting = game:GetService("Lighting")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const expect = JestGlobals.expect
const it = JestGlobals.it

-- Throwaway: asks Roblox how the old and the new light settings hang together.
it("probe", function()
	local lines: { string } = {}
	local function try(label: string, run: () -> any)
		local ok, value = pcall(run)
		table.insert(lines, `{label}: {value}{if ok then "" else " (error)"}`)
	end
	local function state(label: string)
		table.insert(lines, `== {label}`)
		try("style", function()
			return Lighting.LightingStyle
		end)
		try("quality", function()
			return Lighting.PrioritizeLightingQuality
		end)
		try("technology", function()
			return (Lighting :: any).Technology
		end)
		for _, name in { "Technology", "LightingStyle", "PrioritizeLightingQuality" } do
			try(`{name} differs from Roblox's own`, function()
				return Lighting:IsPropertyModified(name)
			end)
		end
	end

	local styleBefore, qualityBefore = Lighting.LightingStyle, Lighting.PrioritizeLightingQuality
	state("as loaded")
	local heard: { string } = {}
	local connection = Lighting.Changed:Connect(function(name: string)
		table.insert(heard, name)
	end)
	for _, style in { Enum.LightingStyle.Soft, Enum.LightingStyle.Realistic } do
		for _, quality in { true, false } do
			table.clear(heard)
			Lighting.LightingStyle = style
			Lighting.PrioritizeLightingQuality = quality
			task.wait(0.1)
			state(`set by script to {style.Name}, {quality}. Heard: {table.concat(heard, ", ")}`)
		end
	end
	connection:Disconnect()
	Lighting.LightingStyle, Lighting.PrioritizeLightingQuality = styleBefore, qualityBefore
	try("size when written to a file", function()
		local service = game:GetService("SerializationService") :: any
		return buffer.len(service:SerializeInstancesAsync({ Lighting }))
	end)

	expect(table.concat(lines, "\n")).toBe("")
end)
