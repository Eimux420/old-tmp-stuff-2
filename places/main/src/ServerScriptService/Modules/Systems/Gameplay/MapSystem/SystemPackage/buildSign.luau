--!strict

const Finished = require("@game/ServerScriptService/Modules/Shared/Finished")
const Shapes = require("./Shapes")

-- The back of a finished sign with its legs is this far behind its middle, and the
-- words stand so much further.
const MODEL_BACK, IN_FRONT = 0.46, 0.03
const PLATE = 0.05

-- The models have their words only on the front. So the plain words of the back
-- move to a clear plate just behind the model.
local function showBack(parent: Instance, board: Part)
	for _, words in board:GetChildren() do
		if words:IsA("SurfaceGui") and words.Face == Enum.NormalId.Back then
			const size = Vector3.new(board.Size.X, board.Size.Y, PLATE)
			const behind = CFrame.new(0, 0, MODEL_BACK + IN_FRONT - PLATE / 2)
			const plate =
				Shapes.box(parent, "SignBack", size, board.CFrame * behind, Color3.new(1, 1, 1))
			plate.Transparency = 1
			plate.CanCollide, plate.CanQuery, plate.CastShadow = false, false, false
			words.Enabled = true
			words.Parent = plate
		end
	end
end

--[[
	A board on two legs, as Shapes.sign makes it, with the finished model of this
	name over it. The answer is the plain board. What a system writes on it stands
	in front of the model, and cars bump into it. Without isOneSided it reads the
	same from behind.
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
	if Finished.put({ Name = name, At = place, Parent = parent, Blocks = { plain } }) then
		showBack(plain, board)
	end
	for _, piece in plain:GetChildren() do
		piece.Parent = parent
	end
	return board
end

return buildSign
