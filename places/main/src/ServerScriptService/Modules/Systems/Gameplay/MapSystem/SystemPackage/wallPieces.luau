--!strict

export type Opening = {
	-- The middle of the opening, counted from the middle of the wall
	At: number,
	Width: number,
	Bottom: number,
	Top: number,
}

export type Piece = {
	-- X along the wall from its middle, Y up from the floor
	Middle: Vector2,
	Size: Vector2,
}

--[[
	Cuts a wall with doors and windows into the rectangles that are left of it.
	The openings must not overlap, and each lies inside the wall.
]]
local function wallPieces(length: number, height: number, openings: { Opening }): { Piece }
	local pieces: { Piece } = {}
	local function add(left: number, right: number, bottom: number, top: number)
		if right > left and top > bottom then
			table.insert(pieces, {
				Middle = Vector2.new((left + right) / 2, (bottom + top) / 2),
				Size = Vector2.new(right - left, top - bottom),
			})
		end
	end

	local inOrder = table.clone(openings)
	table.sort(inOrder, function(a: Opening, b: Opening): boolean
		return a.At < b.At
	end)
	local from = -length / 2
	for _, opening in inOrder do
		local left, right = opening.At - opening.Width / 2, opening.At + opening.Width / 2
		add(from, left, 0, height)
		add(left, right, 0, opening.Bottom)
		add(left, right, opening.Top, height)
		from = right
	end
	add(from, length / 2, 0, height)
	return pieces
end

return wallPieces
