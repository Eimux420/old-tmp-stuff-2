--!strict

-- The kinds of value an argument can be.
export type Kind = "string" | "number" | "boolean" | "Vector3"

export type Arg = {
	Name: string,
	-- One kind, or several where the argument may be any of them.
	Kinds: { Kind },
	-- Whether a client may leave it out (send nil).
	IsOptional: boolean,
	-- Text: the most characters. Text without a limit is refused.
	MaxLength: number?,
	-- Numbers: whole numbers only, and the smallest and largest allowed.
	IsWhole: boolean?,
	Min: number?,
	Max: number?,
}

export type Remote = {
	Name: string,
	-- True for a client's request to the server, false for the server's
	-- news to clients.
	IsFromClient: boolean,
	-- An unreliable remote may drop or reorder messages, so it carries only
	-- data that is soon out of date.
	IsUnreliable: boolean,
	-- Client remotes: the calls a second each player may make.
	PerSecond: number?,
	-- Client remotes: the calls each player may make at once.
	Burst: number?,
	-- Client remotes: exactly these arguments, in this order.
	Args: { Arg },
}

return {}
