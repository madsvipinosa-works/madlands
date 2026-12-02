-- Starter Town layout and visual style. Read-only data; server/TownBuilder turns this into the safe hub.
-- Sized (~840 studs across, Radius = 420) around the walkable 250x234 multi-gable Town Hall & Great Hall,
-- with watchtowered walls, bright stone paving, and high-poly houses packed side-by-side along clear streets.
return {
	Name = "Starter Town",
	Kind = "Town",
	Radius = 420,
	Depth = 16,
	MaxWalkSlope = 50,
	GrassColor = Color3.fromRGB(78, 112, 56),
	CobbleColor = Color3.fromRGB(186, 178, 166),
	StoneColor = Color3.fromRGB(168, 162, 152),
	DirtColor = Color3.fromRGB(134, 108, 74),

	-- Arrival spawns inside each gate (used depending on which gate the player teleported from).
	Spawns = {
		Default = { Position = Vector3.new(0, 4, -335), LookAt = Vector3.new(0, 4, -45) },
		OutsideZone1 = { Position = Vector3.new(0, 4, -335), LookAt = Vector3.new(0, 4, -45) },
		OutsideZone2 = { Position = Vector3.new(0, 4, 335), LookAt = Vector3.new(0, 4, 145) },
	},

	-- Two gates: South returns to Outside Area 1 (Lv 1-10), North leads to Outside Area 2 (Lv 10-20).
	Gates = {
		South = {
			Name = "Outside Area 1",
			DestinationZone = "OutsideZone1",
			Z = -400,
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
			Z = 400,
			YawDegrees = 180,
			Scale = 1.5,
			PromptKey = Enum.KeyCode.F,
			PromptDistance = 42,
			FadeSeconds = 1.2,
			ReturnDistance = 56,
		},
	},

	-- Perimeter stone wall (Scale 3.8 = ~64 studs tall) + watchtowers (Scale 2.65 = ~82 studs tall, towering ~18 studs above the wall!).
	Wall = {
		Model = "WallPiece",
		Scale = 3.8,
		Sink = 3,
		TowerModel = "WallWatchtower",
		TowerScale = 2.65,
		EastPath = {
			Vector3.new(145, 0, -352),
			Vector3.new(255, 0, -315),
			Vector3.new(348, 0, -235),
			Vector3.new(405, 0, -120),
			Vector3.new(424, 0, 0),
			Vector3.new(405, 0, 120),
			Vector3.new(348, 0, 235),
			Vector3.new(255, 0, 315),
			Vector3.new(145, 0, 352),
		},
		WestPath = {
			Vector3.new(-145, 0, -352),
			Vector3.new(-255, 0, -315),
			Vector3.new(-348, 0, -235),
			Vector3.new(-405, 0, -120),
			Vector3.new(-424, 0, 0),
			Vector3.new(-405, 0, 120),
			Vector3.new(-348, 0, 235),
			Vector3.new(-255, 0, 315),
			Vector3.new(-145, 0, 352),
		},
		Watchtowers = {
			Vector3.new(255, 0, -315), Vector3.new(382, 0, -175), Vector3.new(424, 0, 0), Vector3.new(382, 0, 175), Vector3.new(255, 0, 315),
			Vector3.new(-255, 0, -315), Vector3.new(-382, 0, -175), Vector3.new(-424, 0, 0), Vector3.new(-382, 0, 175), Vector3.new(-255, 0, 315),
		},
	},

	-- Cobblestone streets & Central Fountain Plaza (just south of the Town Hall's grand front staircase).
	PlazaCenter = Vector3.new(0, 0, -45),
	PlazaRadius = 56,
	FountainModel = "PlazaFountainHighPoly",
	BenchModel = "TownBenchHighPoly",
	MainStreetWidth = 30,
	CrossStreetWidth = 26,
	SideStreets = {
		{ Center = Vector3.new(0, -2, -45), Size = Vector3.new(580, 4, 26) }, -- Main East-West Cross Avenue through Central Plaza
		{ Center = Vector3.new(0, -2, -244), Size = Vector3.new(520, 4, 22) }, -- South Cross Lane
		{ Center = Vector3.new(-152, -2, 30), Size = Vector3.new(22, 4, 560) }, -- West Flanking Boulevard around Town Hall
		{ Center = Vector3.new(152, -2, 30), Size = Vector3.new(22, 4, 560) }, -- East Flanking Boulevard around Town Hall
		{ Center = Vector3.new(0, -2, 296), Size = Vector3.new(420, 4, 22) }, -- North Cross Boulevard behind Town Hall
	},

	-- Walkable 250x234 Multi-Gable Town Hall & Great Hall (carries its own 208x184x10 stone terrace & 4 staircases).
	TownHall = {
		Model = "TownHallHighPoly",
		Position = Vector3.new(0, 0, 145), -- South stairs land at Z = +28 facing Central Plaza (-45); North stairs at Z = +262
		YawDegrees = 0, -- Built facing -Z (South Plaza)
		Scale = 1.0,
	},

	-- West Quarter cobblestone Market Square.
	MarketSquare = {
		Center = Vector3.new(-225, 0, -45),
		Size = Vector3.new(104, 4, 68),
	},

	-- Small green park pocket tucked neatly into the South-West block.
	Park = {
		Center = Vector3.new(-235, 0, -165),
		Width = 76,
		Depth = 66,
	},

	-- Full-scale high-poly Medieval Houses (stored in ServerStorage.TownModels, front doors facing -Z).
	-- Built at 1:1 player scale (~32-59w x 48-60h x 40d) and placed right beside each other along cobblestone streets.
	HouseSink = 0.15,
	HouseScale = {
		MedievalHouse_A = 1.0,
		MedievalHouse_B = 1.0,
		MedievalHouse_C = 1.0,
		MedievalHouse_D = 1.0,
	},
	Houses = {
		-- South Main Boulevard (Z = -345 to -115, doors facing X = 0 boulevard): tight side-by-side rows!
		{ Model = "MedievalHouse_A", Position = Vector3.new(-36, 0, -336), Faces = Vector3.new(0, 0, -336) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(-36, 0, -296), Faces = Vector3.new(0, 0, -296) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(-38, 0, -198), Faces = Vector3.new(0, 0, -198) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(-36, 0, -156), Faces = Vector3.new(0, 0, -156) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(-36, 0, -116), Faces = Vector3.new(0, 0, -116) },

		{ Model = "MedievalHouse_D", Position = Vector3.new(36, 0, -336), Faces = Vector3.new(0, 0, -336) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(36, 0, -296), Faces = Vector3.new(0, 0, -296) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(38, 0, -198), Faces = Vector3.new(0, 0, -198) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(36, 0, -156), Faces = Vector3.new(0, 0, -156) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(36, 0, -116), Faces = Vector3.new(0, 0, -116) },

		-- South Cross Lane (Z = -244): tight side-by-side rows facing the lane
		{ Model = "MedievalHouse_A", Position = Vector3.new(-92, 0, -276), Faces = Vector3.new(-92, 0, -244) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(-196, 0, -278), Faces = Vector3.new(-196, 0, -244) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(-240, 0, -276), Faces = Vector3.new(-240, 0, -244) },

		{ Model = "MedievalHouse_D", Position = Vector3.new(92, 0, -276), Faces = Vector3.new(92, 0, -244) },
		{ Model = "MedievalHouse_C", Position = Vector3.new(198, 0, -278), Faces = Vector3.new(198, 0, -244) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(252, 0, -276), Faces = Vector3.new(252, 0, -244) },

		{ Model = "MedievalHouse_B", Position = Vector3.new(94, 0, -210), Faces = Vector3.new(94, 0, -244) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(196, 0, -210), Faces = Vector3.new(196, 0, -244) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(236, 0, -210), Faces = Vector3.new(236, 0, -244) },

		-- West Market Square & Cross Avenue (Z = -45)
		{ Model = "MedievalHouse_B", Position = Vector3.new(-96, 0, -88), Faces = Vector3.new(-96, 0, -45) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(-202, 0, -102), Faces = Vector3.new(-202, 0, -45) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(-242, 0, -102), Faces = Vector3.new(-242, 0, -45) },

		{ Model = "MedievalHouse_D", Position = Vector3.new(-96, 0, -2), Faces = Vector3.new(-96, 0, -45) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(-204, 0, 12), Faces = Vector3.new(-204, 0, -45) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(-248, 0, 12), Faces = Vector3.new(-248, 0, -45) },
		{ Model = "MedievalHouse_C", Position = Vector3.new(-316, 0, -45), Faces = Vector3.new(-225, 0, -45), Scale = 1.12 }, -- Grand Bank & Guild Manor

		-- East Training Avenue (Z = -45)
		{ Model = "MedievalHouse_A", Position = Vector3.new(96, 0, -88), Faces = Vector3.new(96, 0, -45) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(206, 0, -102), Faces = Vector3.new(206, 0, -45) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(250, 0, -102), Faces = Vector3.new(250, 0, -45) },

		{ Model = "MedievalHouse_C", Position = Vector3.new(102, 0, 4), Faces = Vector3.new(102, 0, -45), Scale = 1.08 }, -- Grand Town Inn & Tavern
		{ Model = "MedievalHouse_A", Position = Vector3.new(206, 0, 12), Faces = Vector3.new(206, 0, -45) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(248, 0, 12), Faces = Vector3.new(248, 0, -45) },
		{ Model = "MedievalHouse_C", Position = Vector3.new(318, 0, -45), Faces = Vector3.new(235, 0, -45), Scale = 1.12 }, -- Adventurers' Barracks Manor

		-- West & East Flanking Boulevards beside the Town Hall (X = ±152, clear of Town Hall terrace)
		{ Model = "MedievalHouse_A", Position = Vector3.new(-190, 0, 76), Faces = Vector3.new(-152, 0, 76) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(-192, 0, 118), Faces = Vector3.new(-152, 0, 118) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(-190, 0, 162), Faces = Vector3.new(-152, 0, 162) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(-190, 0, 202), Faces = Vector3.new(-152, 0, 202) },

		{ Model = "MedievalHouse_D", Position = Vector3.new(190, 0, 76), Faces = Vector3.new(152, 0, 76) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(192, 0, 118), Faces = Vector3.new(152, 0, 118) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(190, 0, 162), Faces = Vector3.new(152, 0, 162) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(190, 0, 202), Faces = Vector3.new(152, 0, 202) },

		-- North Cross Boulevard (Z = 296, leading to North Gate)
		{ Model = "MedievalHouse_B", Position = Vector3.new(-106, 0, 332), Faces = Vector3.new(-106, 0, 296) },
		{ Model = "MedievalHouse_A", Position = Vector3.new(-62, 0, 330), Faces = Vector3.new(-62, 0, 296) },
		{ Model = "MedievalHouse_D", Position = Vector3.new(62, 0, 330), Faces = Vector3.new(62, 0, 296) },
		{ Model = "MedievalHouse_B", Position = Vector3.new(106, 0, 332), Faces = Vector3.new(106, 0, 296) },
	},

	-- West Quarter Market Stalls (6 high-poly stalls from ServerStorage.TownModels lining the Market Square).
	MarketStalls = {
		{ Model = "MarketStall_Red", Position = Vector3.new(-197, 0, -70), Faces = Vector3.new(-197, 0, -45) },
		{ Model = "MarketStall_Blue", Position = Vector3.new(-225, 0, -70), Faces = Vector3.new(-225, 0, -45) },
		{ Model = "MarketStall_Red", Position = Vector3.new(-253, 0, -70), Faces = Vector3.new(-253, 0, -45) },
		{ Model = "MarketStall_Blue", Position = Vector3.new(-197, 0, -20), Faces = Vector3.new(-197, 0, -45) },
		{ Model = "MarketStall_Red", Position = Vector3.new(-225, 0, -20), Faces = Vector3.new(-225, 0, -45) },
		{ Model = "MarketStall_Blue", Position = Vector3.new(-253, 0, -20), Faces = Vector3.new(-253, 0, -45) },
	},

	-- East Quarter Training Yard: fenced dirt arena with 5 target dummies.
	TrainingYard = {
		Center = Vector3.new(235, 0, -45),
		Size = Vector3.new(64, 0, 56),
		Dummies = {
			Vector3.new(248, 0, -61),
			Vector3.new(252, 0, -53),
			Vector3.new(254, 0, -45),
			Vector3.new(252, 0, -37),
			Vector3.new(248, 0, -29),
		},
	},

	-- Boulevard & plaza lantern posts.
	Lanterns = {
		Vector3.new(-17, 0, -320), Vector3.new(17, 0, -320),
		Vector3.new(-17, 0, -215), Vector3.new(17, 0, -215),
		Vector3.new(-17, 0, -120), Vector3.new(17, 0, -120),
		Vector3.new(-38, 0, -83), Vector3.new(38, 0, -83),
		Vector3.new(-38, 0, -7), Vector3.new(38, 0, -7),
		Vector3.new(-17, 0, 315), Vector3.new(17, 0, 315),
		Vector3.new(-138, 0, 90), Vector3.new(138, 0, 90),
		Vector3.new(-138, 0, 195), Vector3.new(138, 0, 195),
	},

	-- Trees in the green park pocket and plaza corners.
	Trees = {
		Scale = { 1.5, 2.0 },
		TrunkColor = Color3.fromRGB(96, 68, 44),
		Leaves = {
			Color3.fromRGB(58, 102, 48),
			Color3.fromRGB(72, 120, 54),
			Color3.fromRGB(50, 90, 52),
			Color3.fromRGB(96, 128, 56),
		},
		Spots = {
			-- South-West Green Park (planted directly in grass)
			Vector3.new(-212, 0, -185), Vector3.new(-258, 0, -185),
			Vector3.new(-258, 0, -145), Vector3.new(-212, 0, -145),
			-- Central Plaza & Boulevard Trees (planted in circular stone-brick planter beds!)
			Vector3.new(-64, 0, -45), Vector3.new(64, 0, -45),
			Vector3.new(-46, 0, -86), Vector3.new(46, 0, -86),
			Vector3.new(-46, 0, -4), Vector3.new(46, 0, -4),
			Vector3.new(-20, 0, -268), Vector3.new(20, 0, -268),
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
