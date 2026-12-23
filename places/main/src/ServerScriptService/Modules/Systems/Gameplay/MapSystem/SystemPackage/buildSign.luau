--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Shapes = require("./Shapes")

--[[
	A board on two legs, as Shapes.sign makes it, with the finished model of this
	name over it. The answer is the plain board. What a system writes on it stands
	in front of the model, and cars bump into it.
]]
local function buildSign(
	parent: Instance,
	name: string,
	text: string,
	place: CFrame,
	size: Vector2,
	isOneSided: boolean?
): Part
	const plain: Instance = Instance.new("Folder")
	const board = Shapes.sign(plain, text, place, size, isOneSided)
	Finished.put({ Name = name, At = place, Parent = parent, Blocks = { plain } })
	for _, piece in plain:GetChildren() do
		piece.Parent = parent
	end
	return board
end

return buildSign
