--!strict

const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const cleanup = Vide.cleanup
const create = Vide.create

export type Props = {
	Name: string,
	-- In parts of the screen's height, both ways
	Size: () -> Vector2,
	Position: UDim2,
	AnchorPoint: Vector2,
	-- Called with where every thumb on the pad is, each time one moves: from 0
	-- (left) to 1 (right), and from 0 (the bottom) to 1 (the top).
	OnThumbs: (thumbs: { Vector2 }) -> (),
	Children: { any },
}

--[[
	A part of a touch screen that follows every thumb on it. A thumb belongs to
	the pad it came down on until it lifts, so it can slide from one button to
	the next, or off the edge.
]]
local function touchPad(props: Props): Frame
	local thumbs: { [InputObject]: Vector2? } = {}
	local pad: Frame

	local function report()
		local places: { Vector2 } = {}
		for _, place in thumbs do
			if place then
				table.insert(places, place)
			end
		end
		props.OnThumbs(places)
	end

	local function follow(input: InputObject)
		local corner, size = pad.AbsolutePosition, pad.AbsoluteSize
		thumbs[input] = Vector2.new(
			math.clamp((input.Position.X - corner.X) / size.X, 0, 1),
			math.clamp(1 - (input.Position.Y - corner.Y) / size.Y, 0, 1)
		)
		report()
	end

	pad = create("Frame")({
		Name = props.Name,
		Active = true,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = function()
			local size = props.Size()
			return UDim2.fromScale(size.X, size.Y)
		end,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,

		InputBegan = function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.Touch
				and input.UserInputState == Enum.UserInputState.Begin
			then
				follow(input)
			end
		end,

		props.Children,
	})

	cleanup(pad)
	cleanup(UserInputService.InputChanged:Connect(function(input: InputObject)
		if thumbs[input] then
			follow(input)
		end
	end))
	cleanup(UserInputService.InputEnded:Connect(function(input: InputObject)
		if thumbs[input] then
			thumbs[input] = nil
			report()
		end
	end))
	cleanup(function()
		props.OnThumbs({})
	end)
	return pad
end

return touchPad
