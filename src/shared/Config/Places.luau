-- Maps each Roblox PlaceId in the experience to its zone key. Read-only data.
-- All places share the same Rojo codebase; init.server reads this to know whether to build
-- OutsideZone1, StarterTown, or OutsideZone2.
return {
	-- Set DevZone = "StarterTown" temporarily in Studio to preview Starter Town in your current place.
	-- Leave nil to pick the zone automatically from game.PlaceId (falling back to DefaultZone).
	DevZone = "StarterTown",

	DefaultZone = "OutsideZone1",

	-- PlaceId -> Zone key
	ByPlaceId = {
		[134410664176998] = "OutsideZone1", -- Madlands RPG (Outside Area 1)
		-- Once you add Starter Town in Asset Manager -> Places, add its PlaceId here:
		-- [1234567890] = "StarterTown",
	},

	-- Zone key -> PlaceId (used by gates for TeleportService; 0 = not connected yet)
	PlaceIds = {
		OutsideZone1 = 134410664176998,
		StarterTown = 0,
		OutsideZone2 = 0,
	},
}
