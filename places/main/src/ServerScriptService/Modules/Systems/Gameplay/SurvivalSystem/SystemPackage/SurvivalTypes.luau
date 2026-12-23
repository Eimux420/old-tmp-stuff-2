--!strict

-- What a player's save holds of their bars.
export type Contents = {
	-- Both from 0 to 100
	warmth: number,
	hunger: number,
	-- Seconds of all play
	played: number,
}

return {}
