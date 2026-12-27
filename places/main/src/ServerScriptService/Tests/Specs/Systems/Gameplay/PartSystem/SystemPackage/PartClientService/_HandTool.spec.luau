--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HandTool = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_HandTool"
)

const RED = Color3.fromRGB(176, 42, 36)
-- The red handle of the plain wrench, from the head of the bolt
const HANDLE = Vector3.new(0, 0.86, -0.06)
const SLEEVE = Color3.fromRGB(20, 90, 200)
-- The way to the elbow
const ARM = Vector3.new(0.7, -0.6, -0.9)

local made: { Instance } = {}
local tools: { HandTool.HandTool } = {}
local bolt: Attachment

local function hold(toolId: string): HandTool.HandTool
	local tool = HandTool.new(toolId, SLEEVE)
	table.insert(tools, tool)
	return tool
end

local function partsOf(tool: HandTool.HandTool): { BasePart }
	local parts: { BasePart } = {}
	for _, piece in tool.Model:GetDescendants() do
		if piece:IsA("BasePart") then
			table.insert(parts, piece)
		end
	end
	return parts
end

local function handleOf(tool: HandTool.HandTool): BasePart
	for _, part in partsOf(tool) do
		if part.Color:ToHex() == RED:ToHex() then
			return part
		end
	end
	error("no red handle")
end

-- A finished wrench as it comes back from Roblox: loose and solid, with its mesh turned
-- and its zero point away from every part's middle. Its handle is where the plain one is.
local function finishWrench()
	local folder = Instance.new("Folder")
	folder.Name = "Models"
	table.insert(made, folder)
	local model = Instance.new("Model")
	model.Name = "wrench"
	local zero = CFrame.new(30, 4, -7) * CFrame.Angles(0.4, 2, -1)
	local function add(name: string, middle: Vector3, colour: Color3): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Size = Vector3.new(0.2, 0.5, 0.1)
		part.Color = colour
		part.CFrame = zero * CFrame.new(middle) * CFrame.Angles(0, math.pi, 0)
		part.Parent = model
		return part
	end
	local head = add("Head", Vector3.new(0, 0.1, 0.01), Color3.new(1, 1, 1))
	local handle = add("Handle", HANDLE, RED)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = head, handle
	weld.Parent = head
	local mount = Instance.new("Attachment")
	mount.Name = "Mount"
	mount.CFrame = head.CFrame:ToObjectSpace(zero)
	mount.Parent = head
	model.PrimaryPart = head
	model.Parent = folder
	folder.Parent = ReplicatedStorage
end

beforeEach(function()
	local wheel = Instance.new("Part")
	table.insert(made, wheel)
	wheel.Anchored = true
	wheel.CFrame = CFrame.new(12, 40, -5) * CFrame.Angles(0.1, 0.7, 0)
	wheel.Parent = workspace
	bolt = Instance.new("Attachment")
	bolt.CFrame = CFrame.new(0.2, 0.3, -0.5) * CFrame.Angles(0, 1, 0)
	bolt.Parent = wheel
end)

afterEach(function()
	for _, tool in tools do
		tool:Destroy()
	end
	table.clear(tools)
	for _, thing in made do
		thing:Destroy()
	end
	table.clear(made)
end)

describe("HandTool", function()
	it("is made of plain parts while there is no finished model", function()
		local wrench = hold("wrench")
		expect(wrench.Model.Name).toBe("Tool in hand")
		expect(wrench.Model.Parent).toBe(workspace)
		expect(#partsOf(wrench)).toBe(5)
	end)

	it("is the finished model as soon as there is one", function()
		finishWrench()
		local wrench = hold("wrench")
		expect(wrench.Model.Name).toBe("Tool in hand")
		expect(wrench.Model.Parent).toBe(workspace)
		expect(#partsOf(wrench)).toBe(2)
		-- The others have no model yet.
		expect(#partsOf(hold("socket_set"))).toBe(4)
		expect(#partsOf(hold("ratchet"))).toBe(5)
	end)

	it("puts the finished wrench on the bolt where the plain one was", function()
		local plain = hold("wrench")
		finishWrench()
		local finished = hold("wrench")
		local mount = finished.Model:FindFirstChild("Mount", true) :: Attachment
		for level = 0, 8 do
			plain:Place(bolt, level, ARM)
			finished:Place(bolt, level, ARM)
			expect((mount.WorldPosition - bolt.WorldPosition).Magnitude).toBeLessThan(0.001)
			local apart = handleOf(finished).Position - handleOf(plain).Position
			expect(apart.Magnitude).toBeLessThan(0.001)
		end
	end)

	it.each({
		{ Tool = "wrench", Degrees = 8 },
		{ Tool = "socket_set", Degrees = 0 },
		{ Tool = "ratchet", Degrees = 0 },
	})("leans the $Tool $Degrees degrees out to the player", function(row)
		local tool = hold(row.Tool)
		tool:Place(bolt, 0, ARM)
		local lean = tool.Model:GetPivot().UpVector:Dot(bolt.WorldCFrame.LookVector)
		expect(math.deg(math.asin(lean))).toBeCloseTo(row.Degrees, 1)
	end)

	it("holds still and is in nobody's way", function()
		local plain = hold("wrench")
		finishWrench()
		for _, tool in { plain, hold("wrench") } do
			for _, part in partsOf(tool) do
				expect(part.Anchored).toBe(true)
				for _, is in { part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow } do
					expect(is).toBe(false)
				end
			end
		end
	end)

	it("has a hand around the middle of the handle, with the thumb to the bolt", function()
		local wrench = hold("wrench")
		for level = 0, 8, 0.5 do
			wrench:Place(bolt, level, ARM)
			local fist, handle = wrench.Hand.Fist:GetPivot(), handleOf(wrench)
			expect((fist.Position - handle.Position).Magnitude).toBeLessThan(0.001)
			expect((-fist.UpVector):FuzzyEq(handle.CFrame.UpVector, 0.001)).toBe(true)
		end
		local sleeve = wrench.Hand.Sleeve:FindFirstChildWhichIsA("BasePart") :: BasePart
		expect(sleeve.Color:ToHex()).toBe(SLEEVE:ToHex())
	end)

	it("goes away as a whole", function()
		local wrench = hold("wrench")
		wrench:Destroy()
		expect(wrench.Model.Parent).toBeNil()
		expect(wrench.Hand.Model.Parent).toBeNil()
	end)
end)
