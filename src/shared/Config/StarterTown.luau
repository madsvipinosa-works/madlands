-- Starter Town layout and visual style. Read-only data; server/TownBuilder turns this into the safe hub.
-- Dense medieval-fantasy walled town (~680 studs across, Radius = 340) with watchtowered walls,
-- bright stone paving, tightly packed timber-framed blocks, a lower Market/Fountain Plaza, and an
-- elevated stone Town Hall Terrace with grand staircases.
return {
	Name = "Starter Town",
	Kind = "Town",
	Radius = 340,
	Depth = 16,
	MaxWalkSlope = 50,
	GrassColor = Color3.fromRGB(78, 112, 56),
	CobbleColor = Color3.fromRGB(186, 178, 166),
	StoneColor = Color3.fromRGB(168, 162, 152),
	DirtColor = Color3.fromRGB(134, 108, 74),

	-- Arrival spawns inside each gate (used depending on which gate the player teleported from).
	Spawns = {
		Default = { Position = Vector3.new(0, 4, -248), LookAt = Vector3.new(0, 4, 0) },
		OutsideZone1 = { Position = Vector3.new(0, 4, -248), LookAt = Vector3.new(0, 4, 0) },
		OutsideZone2 = { Position = Vector3.new(0, 4, 248), LookAt = Vector3.new(0, 4, 0) },
	},

	-- Two gates: South returns to Outside Area 1 (Lv 1-10), North leads to Outside Area 2 (Lv 10-20).
	Gates = {
		South = {
			Name = "Outside Area 1",
			DestinationZone = "OutsideZone1",
			Z = -320,
			YawDegrees = 0,
			Scale = 1.5,
			PromptKey = Enum.KeyCode.F,
			PromptDistance = 42,
			FadeSeconds = 1.2,
			ReturnDistance = 56,
		},
		North = {
			Name = "Outside Area 2",
			DestinationZone = "OutsideZone2",
			Z = 320,
			YawDegrees = 180,
			Scale = 1.5,
			PromptKey = Enum.KeyCode.F,
			PromptDistance = 42,
			FadeSeconds = 1.2,
			ReturnDistance = 56,
		},
	},

	-- Perimeter stone wall (Scale 3.8 matches the 1.5x gatehouses) + watchtowers along the curve.
	Wall = {
		Model = "WallPiece",
		Scale = 3.8,
		Sink = 3,
		TowerModel = "WallWatchtower",
		TowerScale = 1.35,
		EastPath = {
			Vector3.new(145, 0, -274),
			Vector3.new(225, 0, -240),
			Vector3.new(295, 0, -170),
			Vector3.new(335, 0, -85),
			Vector3.new(348, 0, 0),
			Vector3.new(335, 0, 85),
			Vector3.new(295, 0, 170),
			Vector3.new(225, 0, 240),
			Vector3.new(145, 0, 274),
		},
		WestPath = {
			Vector3.new(-145, 0, -274),
			Vector3.new(-225, 0, -240),
			Vector3.new(-295, 0, -170),
			Vector3.new(-335, 0, -85),
			Vector3.new(-348, 0, 0),
			Vector3.new(-335, 0, 85),
			Vector3.new(-295, 0, 170),
			Vector3.new(-225, 0, 240),
			Vector3.new(-145, 0, 274),
		},
		Watchtowers = {
			Vector3.new(225, 0, -240), Vector3.new(318, 0, -128), Vector3.new(348, 0, 0), Vector3.new(318, 0, 128), Vector3.new(225, 0, 240),
			Vector3.new(-225, 0, -240), Vector3.new(-318, 0, -128), Vector3.new(-348, 0, 0), Vector3.new(-318, 0, 128), Vector3.new(-225, 0, 240),
		},
	},

	-- Cobblestone streets & Central Plaza.
	PlazaRadius = 56,
	MainStreetWidth = 26,
	CrossStreetWidth = 22,

	-- Elevated Stone Terrace for the Town Hall (centered north of the Fountain Plaza, with grand stairs).
	Terrace = {
		Center = Vector3.new(0, 0, 118),
		Width = 112,
		Depth = 88,
		Height = 10,
		StairWidth = 26,
	},

	-- Town Hall sitting atop the elevated terrace.
	TownHall = {
		Model = "TownHallHighPoly",
		Position = Vector3.new(0, 10, 124),
		Faces = Vector3.new(0, 10, 0),
		Scale = 1.45,
		-- Primitive fallback dimensions if mesh is not loaded:
		Width = 60,
		Depth = 34,
		Height = 28,
		TowerWidth = 16,
		TowerHeight = 84,
		WallColor = Color3.fromRGB(224, 212, 188),
		StoneColor = Color3.fromRGB(154, 150, 144),
		RoofColor = Color3.fromRGB(168, 86, 62),
		TimberColor = Color3.fromRGB(78, 52, 34),
	},

	-- West Quarter cobblestone Market Square.
	MarketSquare = {
		Center = Vector3.new(-135, 0, 0),
		Size = Vector3.new(96, 4, 86),
	},

	-- Small green park pocket tucked neatly beside the inner stone terrace (matching the reference layout).
	Park = {
		Center = Vector3.new(-135, 0, -130),
		Width = 68,
		Depth = 56,
	},

	-- High-poly town building set (stored in ServerStorage.TownModels, fallback to Models.houses).
	-- Dense city blocks lining the boulevards, side streets, and outer ring.
	HouseSink = 0.25,
	HouseScale = {
		TownHouse = 1.45,
		TownCottage = 1.4,
		TownMerchantHouse = 1.45,
		TownBank = 1.5,
		TownInn = 1.5,
		TownBarracks = 1.5,
		VillageChiefHouse = 1.85,
		VillageCottage = 1.75,
		VillageFarmhouse = 1.8,
	},
	Houses = {
		-- South Boulevard (tightly lined both sides)
		{ Model = "TownCottage", Position = Vector3.new(-44, 0, -242), Faces = Vector3.new(0, 0, -240) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(44, 0, -242), Faces = Vector3.new(0, 0, -240) },
		{ Model = "TownHouse", Position = Vector3.new(-48, 0, -200), Faces = Vector3.new(0, 0, -198) },
		{ Model = "TownCottage", Position = Vector3.new(46, 0, -200), Faces = Vector3.new(0, 0, -198) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-46, 0, -158), Faces = Vector3.new(0, 0, -156) },
		{ Model = "TownHouse", Position = Vector3.new(48, 0, -158), Faces = Vector3.new(0, 0, -156) },
		{ Model = "TownCottage", Position = Vector3.new(-46, 0, -116), Faces = Vector3.new(0, 0, -114) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(46, 0, -116), Faces = Vector3.new(0, 0, -114) },
		{ Model = "TownHouse", Position = Vector3.new(-48, 0, -74), Faces = Vector3.new(0, 0, -72) },
		{ Model = "TownCottage", Position = Vector3.new(48, 0, -74), Faces = Vector3.new(0, 0, -72) },

		-- South-West Quarter (around the Park Pocket & inner ring)
		{ Model = "TownHouse", Position = Vector3.new(-92, 0, -236), Faces = Vector3.new(-92, 0, -180) },
		{ Model = "TownCottage", Position = Vector3.new(-142, 0, -225), Faces = Vector3.new(-135, 0, -170) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-194, 0, -198), Faces = Vector3.new(-160, 0, -150) },
		{ Model = "TownHouse", Position = Vector3.new(-240, 0, -156), Faces = Vector3.new(-190, 0, -120) },
		{ Model = "TownCottage", Position = Vector3.new(-276, 0, -104), Faces = Vector3.new(-220, 0, -80) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-225, 0, -74), Faces = Vector3.new(-170, 0, -45) },
		{ Model = "TownHouse", Position = Vector3.new(-94, 0, -78), Faces = Vector3.new(-120, 0, -100) },

		-- West Quarter (Market Square & Bank Vault)
		{ Model = "TownBank", Position = Vector3.new(-225, 0, 0), Faces = Vector3.new(-135, 0, 0) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-278, 0, -34), Faces = Vector3.new(-220, 0, -10) },
		{ Model = "TownCottage", Position = Vector3.new(-278, 0, 38), Faces = Vector3.new(-220, 0, 15) },
		{ Model = "TownHouse", Position = Vector3.new(-218, 0, 82), Faces = Vector3.new(-160, 0, 45) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-264, 0, 128), Faces = Vector3.new(-200, 0, 95) },
		{ Model = "TownCottage", Position = Vector3.new(-155, 0, 88), Faces = Vector3.new(-135, 0, 35) },
		{ Model = "TownHouse", Position = Vector3.new(-108, 0, 74), Faces = Vector3.new(-80, 0, 25) },

		-- South-East Quarter (dense residential blocks)
		{ Model = "TownCottage", Position = Vector3.new(92, 0, -236), Faces = Vector3.new(92, 0, -180) },
		{ Model = "TownHouse", Position = Vector3.new(142, 0, -225), Faces = Vector3.new(135, 0, -170) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(194, 0, -198), Faces = Vector3.new(160, 0, -150) },
		{ Model = "TownCottage", Position = Vector3.new(240, 0, -156), Faces = Vector3.new(190, 0, -120) },
		{ Model = "TownHouse", Position = Vector3.new(276, 0, -104), Faces = Vector3.new(220, 0, -80) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(138, 0, -145), Faces = Vector3.new(90, 0, -145) },
		{ Model = "TownCottage", Position = Vector3.new(192, 0, -110), Faces = Vector3.new(140, 0, -80) },
		{ Model = "TownHouse", Position = Vector3.new(105, 0, -76), Faces = Vector3.new(80, 0, -40) },

		-- East Quarter (Barracks & Training Yard)
		{ Model = "TownBarracks", Position = Vector3.new(238, 0, 0), Faces = Vector3.new(148, 0, 0) },
		{ Model = "TownHouse", Position = Vector3.new(280, 0, -42), Faces = Vector3.new(220, 0, -15) },
		{ Model = "TownCottage", Position = Vector3.new(280, 0, 44), Faces = Vector3.new(220, 0, 15) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(222, 0, 88), Faces = Vector3.new(165, 0, 50) },
		{ Model = "TownHouse", Position = Vector3.new(122, 0, 86), Faces = Vector3.new(122, 0, 30) },

		-- North Quarter (Inn, Town Hall flank blocks, North Gate approach)
		{ Model = "TownInn", Position = Vector3.new(108, 0, 148), Faces = Vector3.new(40, 0, 110) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-108, 0, 148), Faces = Vector3.new(-40, 0, 110) },
		{ Model = "TownHouse", Position = Vector3.new(-188, 0, 178), Faces = Vector3.new(-135, 0, 145) },
		{ Model = "TownCottage", Position = Vector3.new(188, 0, 178), Faces = Vector3.new(135, 0, 145) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(-130, 0, 224), Faces = Vector3.new(-80, 0, 195) },
		{ Model = "TownHouse", Position = Vector3.new(130, 0, 224), Faces = Vector3.new(80, 0, 195) },
		{ Model = "TownCottage", Position = Vector3.new(-54, 0, 240), Faces = Vector3.new(0, 0, 236) },
		{ Model = "TownMerchantHouse", Position = Vector3.new(54, 0, 240), Faces = Vector3.new(0, 0, 236) },
	},

	-- West Quarter Market Stalls (6 stalls lining the cobblestone Market Square).
	MarketStalls = {
		{ Position = Vector3.new(-110, 0, -34), YawDegrees = 0, AwningColor = Color3.fromRGB(186, 62, 54) },
		{ Position = Vector3.new(-135, 0, -34), YawDegrees = 0, AwningColor = Color3.fromRGB(54, 120, 168) },
		{ Position = Vector3.new(-160, 0, -34), YawDegrees = 0, AwningColor = Color3.fromRGB(196, 148, 52) },
		{ Position = Vector3.new(-110, 0, 34), YawDegrees = 180, AwningColor = Color3.fromRGB(76, 148, 86) },
		{ Position = Vector3.new(-135, 0, 34), YawDegrees = 180, AwningColor = Color3.fromRGB(156, 82, 168) },
		{ Position = Vector3.new(-160, 0, 34), YawDegrees = 180, AwningColor = Color3.fromRGB(186, 62, 54) },
	},

	-- East Quarter Training Yard: fenced dirt arena with 5 target dummies.
	TrainingYard = {
		Center = Vector3.new(148, 0, 0),
		Size = Vector3.new(64, 0, 60),
		Dummies = {
			Vector3.new(162, 0, -20),
			Vector3.new(168, 0, -10),
			Vector3.new(172, 0, 0),
			Vector3.new(168, 0, 10),
			Vector3.new(162, 0, 20),
		},
	},

	-- Boulevard & plaza lantern posts.
	Lanterns = {
		Vector3.new(-16, 0, -230), Vector3.new(16, 0, -230),
		Vector3.new(-16, 0, -170), Vector3.new(16, 0, -170),
		Vector3.new(-16, 0, -110), Vector3.new(16, 0, -110),
		Vector3.new(-16, 0, 210), Vector3.new(16, 0, 210),
		Vector3.new(-38, 0, -38), Vector3.new(38, 0, -38),
		Vector3.new(-38, 0, 38), Vector3.new(38, 0, 38),
		Vector3.new(-82, 0, -15), Vector3.new(-82, 0, 15),
		Vector3.new(82, 0, -15), Vector3.new(82, 0, 15),
	},

	-- Trees in the green park pocket and key town corners.
	Trees = {
		Scale = { 1.4, 1.9 },
		TrunkColor = Color3.fromRGB(96, 68, 44),
		Leaves = {
			Color3.fromRGB(58, 102, 48),
			Color3.fromRGB(72, 120, 54),
			Color3.fromRGB(50, 90, 52),
			Color3.fromRGB(96, 128, 56),
		},
		Spots = {
			-- South-West Park Pocket
			Vector3.new(-116, 0, -150), Vector3.new(-156, 0, -150),
			Vector3.new(-160, 0, -112), Vector3.new(-112, 0, -112),
			-- Plaza & Terrace flanks
			Vector3.new(-68, 0, 48), Vector3.new(68, 0, 48),
			Vector3.new(-82, 0, 185), Vector3.new(82, 0, 185),
			Vector3.new(-215, 0, -145), Vector3.new(215, 0, -145),
		},
	},

	-- Soft sky haze matching Outside Area 1.
	Haze = {
		Density = 0.22,
		Offset = 0.2,
		Color = Color3.fromRGB(196, 214, 232),
		Decay = Color3.fromRGB(150, 170, 196),
		Glare = 0,
		Haze = 1.1,
	},
}
