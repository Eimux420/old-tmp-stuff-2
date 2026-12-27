--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FadingBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_FadingBody"
)

-- A camera this many studs away sees half through the body.
const HALFWAY = 4.25
const FAR = 12

type Body = { Model: Model, Head: Part, Face: Decal, Hat: Part }

local function newBody(): Body
	local model = Instance.new("Model")
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Parent = model
	local face = Instance.new("Decal")
	face.Parent = head
	local accessory = Instance.new("Accessory")
	accessory.Parent = model
	local hat = Instance.new("Part")
	hat.Name = "Handle"
	hat.Parent = accessory
	return { Model = model, Head = head, Face = face, Hat = hat }
end

local function look(body: Body): { number }
	return {
		body.Head.LocalTransparencyModifier,
		body.Face.LocalTransparencyModifier,
		body.Hat.LocalTransparencyModifier,
	}
end

afterEach(function()
	FadingBody:Update(Instance.new("Model"), nil)
end)

describe("FadingBody.fadeAt", function()
	it("leaves the body whole in the open, and hides it from a camera in its head", function()
		expect(FadingBody.fadeAt(8)).toBe(0)
		expect(FadingBody.fadeAt(6)).toBe(0)
		expect(FadingBody.fadeAt(2.5)).toBe(1)
		expect(FadingBody.fadeAt(0.5)).toBe(1)
	end)

	it("goes evenly from the one to the other", function()
		expect(FadingBody.fadeAt(HALFWAY)).toBe(0.5)
		expect(FadingBody.fadeAt(3)).toBeGreaterThan(FadingBody.fadeAt(4))
	end)
end)

describe("FadingBody:Update", function()
	it("fades the whole body, and shows it again", function()
		local body = newBody()
		FadingBody:Update(body.Model, HALFWAY)
		expect(look(body)).toEqual({ 0.5, 0.5, 0.5 })
		FadingBody:Update(body.Model, FAR)
		expect(look(body)).toEqual({ 0, 0, 0 })
	end)

	it("fades it again after Roblox has shown it", function()
		local body = newBody()
		FadingBody:Update(body.Model, HALFWAY)
		body.Head.LocalTransparencyModifier = 0
		body.Hat.LocalTransparencyModifier = 0
		FadingBody:Update(body.Model, HALFWAY)
		expect(look(body)).toEqual({ 0.5, 0.5, 0.5 })
	end)

	it("takes back only what it did when another view begins", function()
		local body = newBody()
		FadingBody:Update(body.Model, HALFWAY)
		-- The van's view hides the parts, and not the face.
		body.Head.LocalTransparencyModifier = 1
		body.Hat.LocalTransparencyModifier = 1
		FadingBody:Update(body.Model, nil)
		expect(look(body)).toEqual({ 1, 0, 1 })
		FadingBody:Update(body.Model, nil)
		expect(look(body)).toEqual({ 1, 0, 1 })
	end)

	it("shows what another view has left faint", function()
		local body = newBody()
		body.Head.LocalTransparencyModifier = 0.5
		body.Face.LocalTransparencyModifier = 0.5
		FadingBody:Update(body.Model, FAR)
		expect(look(body)).toEqual({ 0, 0, 0 })
	end)
end)
