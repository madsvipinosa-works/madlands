-- Builds Starter Town from Config/StarterTown: cobblestone streets, central plaza & fountain, Town Hall with Clock Tower,
-- walled perimeter, houses, West market stalls, East training yard with working combat dummies, and South/North gates.
-- Server only. Loaded by init.server when the current place is StarterTown.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local TeleportService = game:GetService("TeleportService")

local Places = require(ReplicatedStorage.Shared.Config.Places)
local Town = require(ReplicatedStorage.Shared.Config.StarterTown)

local terrain = workspace.Terrain
local folder = Instance.new("Folder")
folder.Name = "StarterTown"
folder.Parent = workspace

-- Make GateEnter right away so client/GateFade can connect immediately.
local gateRemote = ReplicatedStorage:FindFirstChild("GateEnter")
if not gateRemote then
	gateRemote = Instance.new("RemoteEvent")
	gateRemote.Name = "GateEnter"
	gateRemote.Parent = ReplicatedStorage
end

local function part(parent, name, cframe, size, color, material, canCollide)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = if canCollide == nil then true else canCollide
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CFrame = cframe
	p.Parent = parent
	return p
end

local function wedge(parent, name, cframe, size, color, material)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Anchored = true
	w.CanCollide = true
	w.Size = size
	w.Color = color
	w.Material = material or Enum.Material.Slate
	w.CFrame = cframe
	w.Parent = parent
	return w
end

-- Ground & paved stone town interior -----------------------------------------------------------------------
local function buildGround()
	terrain:Clear()
	terrain:SetMaterialColor(Enum.Material.Grass, Town.GrassColor)
	terrain:SetMaterialColor(Enum.Material.Cobblestone, Town.CobbleColor)
	terrain:SetMaterialColor(Enum.Material.Slate, Town.StoneColor)
	terrain:SetMaterialColor(Enum.Material.Ground, Town.DirtColor)

	-- Outer green valley beyond the town walls.
	terrain:FillCylinder(CFrame.new(0, -Town.Depth / 2, 0), Town.Depth, Town.Radius + 240, Enum.Material.Grass)

	-- Gentle green hills outside the walls for a natural horizon.
	local rng = Random.new(41)
	for i = 1, 18 do
		local angle = (i / 18) * math.pi * 2 + rng:NextNumber(-0.15, 0.15)
		local dist = Town.Radius + rng:NextNumber(110, 190)
		local r = rng:NextNumber(70, 110)
		local h = rng:NextNumber(28, 52)
		terrain:FillBall(Vector3.new(math.cos(angle) * dist, h - r, math.sin(angle) * dist), r, Enum.Material.Grass)
	end

	-- Paved stone ground across the entire town interior (no grass inside the walls except the park pocket).
	terrain:FillCylinder(CFrame.new(0, -Town.Depth / 2, 0), Town.Depth, Town.Radius - 2, Enum.Material.Slate)

	-- Cobblestone boulevards, side streets, Central Plaza, and Market Square.
	local pCenter = Town.PlazaCenter or Vector3.zero
	terrain:FillBlock(CFrame.new(0, -2, 0), Vector3.new(Town.MainStreetWidth, 4, (Town.Radius + 8) * 2), Enum.Material.Cobblestone)
	for _, street in Town.SideStreets or {} do
		terrain:FillBlock(CFrame.new(street.Center), street.Size, Enum.Material.Cobblestone)
	end
	terrain:FillCylinder(CFrame.new(pCenter.X, -2, pCenter.Z), 4, Town.PlazaRadius, Enum.Material.Cobblestone)
	local mkt = Town.MarketSquare
	terrain:FillBlock(CFrame.new(mkt.Center.X, -2, mkt.Center.Z), mkt.Size, Enum.Material.Cobblestone)

	-- Dirt floor for the East Training Yard.
	local yard = Town.TrainingYard
	terrain:FillBlock(CFrame.new(yard.Center.X, -2, yard.Center.Z), Vector3.new(yard.Size.X, 4, yard.Size.Z), Enum.Material.Ground)

	-- Neat green park pocket tucked into the South-West block.
	local park = Town.Park
	terrain:FillBlock(CFrame.new(park.Center.X, -2, park.Center.Z), Vector3.new(park.Width, 4, park.Depth), Enum.Material.Grass)
end

-- SpawnLocation + TeleportData arrival routing ---------------------------------------------------------------
local function placeSpawn()
	local def = Town.Spawns.Default
	local spawn = workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.CanTouch = false
	spawn.CanQuery = false
	spawn.CFrame = CFrame.lookAt(def.Position, def.LookAt)
	spawn.Parent = workspace

	-- If a player arrived from a specific gate (e.g. OutsideZone2), place them inside that gate.
	local function routeArrival(player)
		local joinData = player:GetJoinData()
		local fromZone = joinData and type(joinData.TeleportData) == "table" and joinData.TeleportData.FromZone
		local target = fromZone and Town.Spawns[fromZone]
		if not target then
			return
		end
		local character = player.Character or player.CharacterAdded:Wait()
		character:WaitForChild("HumanoidRootPart", 10)
		task.wait(0.15)
		if character.Parent then
			character:PivotTo(CFrame.lookAt(target.Position, target.LookAt))
		end
	end
	Players.PlayerAdded:Connect(routeArrival)
	for _, player in Players:GetPlayers() do
		task.spawn(routeArrival, player)
	end
end

-- Perimeter walls (reusing WallPiece.rbxm, tiled along a smooth Catmull-Rom spline with 0.78x overlap like ZoneBuilder)
local function splinePoints(waypoints)
	local function point(i)
		return waypoints[math.clamp(i, 1, #waypoints)]
	end
	local points = {}
	for i = 1, #waypoints - 1 do
		local p0, p1, p2, p3 = point(i - 1), point(i), point(i + 1), point(i + 2)
		local steps = math.ceil((p2 - p1).Magnitude / 2)
		for s = (if i == 1 then 0 else 1), steps do
			local t = s / steps
			table.insert(points, 0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t ^ 2 + (3 * p1 - p0 - 3 * p2 + p3) * t ^ 3))
		end
	end
	return points
end

local function buildWalls()
	local wallsFolder = Instance.new("Folder")
	wallsFolder.Name = "TownWalls"
	wallsFolder.Parent = folder

	local models = ServerStorage:FindFirstChild("Models")
	local template = models and models:FindFirstChild(Town.Wall.Model)
	if not template then
		warn(`[StarterTown] ServerStorage.Models.{Town.Wall.Model} not found`)
		return
	end

	local base = template:GetPivot()
	local lo, hi = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, p in template:GetDescendants() do
		if p:IsA("MeshPart") or p:IsA("BasePart") then
			local cf = base:Inverse() * p.CFrame
			local half = p.Size / 2
			local r = cf:VectorToWorldSpace(Vector3.new(half.X, 0, 0)):Abs()
				+ cf:VectorToWorldSpace(Vector3.new(0, half.Y, 0)):Abs()
				+ cf:VectorToWorldSpace(Vector3.new(0, 0, half.Z)):Abs()
			lo = Vector3.new(math.min(lo.X, cf.X - r.X), math.min(lo.Y, cf.Y - r.Y), math.min(lo.Z, cf.Z - r.Z))
			hi = Vector3.new(math.max(hi.X, cf.X + r.X), math.max(hi.Y, cf.Y + r.Y), math.max(hi.Z, cf.Z + r.Z))
		end
	end

	local scale = Town.Wall.Scale
	local length = (hi.X - lo.X) * scale
	local y = -Town.Wall.Sink - lo.Y * scale

	local function buildArc(waypoints)
		local wallPoints = splinePoints(waypoints)
		local travelled = length -- place first piece right at the gate wing
		for i = 1, #wallPoints - 1 do
			travelled += (wallPoints[i + 1] - wallPoints[i]).Magnitude
			if travelled >= length * 0.78 then
				travelled = 0
				local a, b = wallPoints[i], wallPoints[math.min(i + 4, #wallPoints)]
				local tangent = (b - a).Unit
				local middle = (a + b) / 2
				local normal = Vector3.new(-tangent.Z, 0, tangent.X)

				local copy = template:Clone()
				copy:ScaleTo(copy:GetScale() * scale)
				copy:PivotTo(CFrame.lookAt(Vector3.new(middle.X, y, middle.Z), Vector3.new(middle.X, y, middle.Z) + normal))
				for _, p in copy:GetDescendants() do
					if p:IsA("BasePart") then
						p.Anchored = true
						p.Material = Enum.Material.Slate
						p.Color = Color3.new(1, 1, 1)
					end
				end
				copy.Parent = wallsFolder
			end
		end
	end

	buildArc(Town.Wall.EastPath)
	buildArc(Town.Wall.WestPath)

	-- High-poly stone watchtowers spaced along the perimeter wall.
	local townModels = ServerStorage:FindFirstChild("TownModels")
	local towerTemplate = townModels and townModels:FindFirstChild(Town.Wall.TowerModel)
	if towerTemplate then
		for i, pos in Town.Wall.Watchtowers do
			local tower = towerTemplate:Clone()
			tower.Name = "Watchtower_" .. i
			tower:ScaleTo(tower:GetScale() * Town.Wall.TowerScale)
			tower:PivotTo(CFrame.lookAt(pos, Vector3.zero))
			local box, size = tower:GetBoundingBox()
			tower:PivotTo(tower:GetPivot() + Vector3.new(0, -(box.Position.Y - size.Y / 2) - Town.Wall.Sink, 0))
			for _, p in tower:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
				end
			end
			tower.Parent = wallsFolder
		end
	end
end

-- Two-way town gates (South -> Outside Area 1, North -> Outside Area 2) --------------------------------------
local function buildGate(key, cfg)
	local gateFolder = Instance.new("Folder")
	gateFolder.Name = key .. "Gate"
	gateFolder.Parent = folder

	local origin = CFrame.new(0, 0, cfg.Z) * CFrame.Angles(0, math.rad(cfg.YawDegrees), 0)
	local models = ServerStorage:FindFirstChild("Models")
	local template = models and models:FindFirstChild("StarterTownGateCurve")

	if template then
		local model = template:Clone()
		local inner = model:FindFirstChild("Gate", true) or model
		inner.Name = key .. "GateModel"
		inner:ScaleTo(inner:GetScale() * cfg.Scale)
		inner:PivotTo(origin * CFrame.new(0, -0.3, 0))
		for _, p in inner:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
			end
		end
		inner.Parent = gateFolder
		if inner ~= model then
			model:Destroy()
		end
	else
		-- Clean stone arch fallback if gate mesh is missing.
		part(gateFolder, "LeftPillar", origin * CFrame.new(-16, 16, 0), Vector3.new(10, 32, 10), Color3.fromRGB(130, 126, 120), Enum.Material.Slate)
		part(gateFolder, "RightPillar", origin * CFrame.new(16, 16, 0), Vector3.new(10, 32, 10), Color3.fromRGB(130, 126, 120), Enum.Material.Slate)
		part(gateFolder, "Arch", origin * CFrame.new(0, 29, 0), Vector3.new(42, 8, 10), Color3.fromRGB(130, 126, 120), Enum.Material.Slate)
	end

	local entering = {}
	local function enter(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if entering[player] or not root then
			return
		end
		entering[player] = true
		local placeId = Places.PlaceIds[cfg.DestinationZone] or 0
		local isSamePlace = placeId == game.PlaceId
		local connected = placeId > 0 and not isSamePlace
		gateRemote:FireClient(player, cfg.Name, connected)
		task.wait(cfg.FadeSeconds)

		local teleported = false
		if connected then
			local options = Instance.new("TeleportOptions")
			options:SetTeleportData({ FromZone = "StarterTown" })
			teleported = pcall(function()
				TeleportService:TeleportAsync(placeId, { player }, options)
			end)
		end

		if not teleported then
			-- Not connected yet (or previewing in Studio): place the player gently back inside the gate.
			local current = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if current then
				local inward = if cfg.Z < 0 then 1 else -1
				local spot = Vector3.new(0, 4, cfg.Z + inward * cfg.ReturnDistance)
				player.Character:PivotTo(CFrame.lookAt(spot, spot + Vector3.new(0, 0, inward)))
			end
		end
		task.wait(2.5)
		entering[player] = nil
	end

	-- Invisible prompt + walk-through trigger just inside the archway.
	local inward = if cfg.Z < 0 then 1 else -1
	local promptPart = part(gateFolder, "GatePrompt", CFrame.new(0, 4, cfg.Z + inward * 14), Vector3.new(2, 2, 2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, false)
	promptPart.Transparency = 1
	promptPart.CanQuery = false
	promptPart.CastShadow = false

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Travel to"
	prompt.ObjectText = cfg.Name
	prompt.KeyboardKeyCode = cfg.PromptKey
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = cfg.PromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(enter)
	prompt.Parent = promptPart

	local touch = part(gateFolder, "Doorway", CFrame.new(0, 8, cfg.Z + inward * 4), Vector3.new(22, 16, 4), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, false)
	touch.Transparency = 1
	touch.CanQuery = false
	touch.CastShadow = false
	touch.Touched:Connect(function(other)
		local player = Players:GetPlayerFromCharacter(other.Parent)
		if player then
			enter(player)
		end
	end)
end

-- Central Plaza: Fountain, Benches, Notice Board -------------------------------------------------------------
local function buildPlaza()
	local plaza = Instance.new("Folder")
	plaza.Name = "CentralPlaza"
	plaza.Parent = folder

	local pc = Town.PlazaCenter or Vector3.zero
	local stone = Color3.fromRGB(142, 138, 132)
	local trim = Color3.fromRGB(168, 164, 156)
	local water = Color3.fromRGB(76, 178, 212)

	-- High-poly sculpted Plaza Fountain from ServerStorage.TownModels (with primitive fallback if missing).
	local townModels = ServerStorage:FindFirstChild("TownModels")
	local fountainTemplate = townModels and townModels:FindFirstChild(Town.FountainModel or "PlazaFountainHighPoly")
	if fountainTemplate then
		local copy = fountainTemplate:Clone()
		copy.Name = "PlazaFountain"
		copy:PivotTo(CFrame.new(pc + Vector3.new(0, 0.5, 0)))
		for _, p in copy:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
			end
		end
		copy.Parent = plaza
	else
		local base = part(plaza, "FountainBase", CFrame.new(pc + Vector3.new(0, 1.4, 0)) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(2.8, 24, 24), stone, Enum.Material.Slate)
		base.Shape = Enum.PartType.Cylinder
		local pool = part(plaza, "FountainWater", CFrame.new(pc + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(1.0, 20.5, 20.5), water, Enum.Material.Glass, false)
		pool.Shape = Enum.PartType.Cylinder
		pool.Transparency = 0.25
		local pillar = part(plaza, "FountainPillar", CFrame.new(pc + Vector3.new(0, 6.5, 0)) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(11, 4, 4), trim, Enum.Material.Slate)
		pillar.Shape = Enum.PartType.Cylinder
		local bowl = part(plaza, "FountainBowl", CFrame.new(pc + Vector3.new(0, 10.6, 0)) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(1.5, 9.6, 9.6), trim, Enum.Material.Slate)
		bowl.Shape = Enum.PartType.Cylinder
		local spout = part(plaza, "FountainSpout", CFrame.new(pc + Vector3.new(0, 12.8, 0)), Vector3.new(1.8, 2.8, 1.8), trim, Enum.Material.Slate)

		local emitter = Instance.new("ParticleEmitter")
		emitter.Color = ColorSequence.new(Color3.fromRGB(190, 235, 255))
		emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1.5) })
		emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
		emitter.Lifetime = NumberRange.new(0.9, 1.4)
		emitter.Rate = 30
		emitter.Speed = NumberRange.new(8, 12)
		emitter.SpreadAngle = Vector2.new(40, 40)
		emitter.Acceleration = Vector3.new(0, -24, 0)
		emitter.Parent = spout
	end

	-- Six benches around the fountain (high-poly sittable TownBenchHighPoly from ServerStorage.TownModels, with fallback).
	local benchTemplate = townModels and townModels:FindFirstChild(Town.BenchModel or "TownBenchHighPoly")
	local wood = Color3.fromRGB(116, 78, 48)
	local iron = Color3.fromRGB(58, 60, 66)
	local function placeBench(parent, cf)
		if benchTemplate then
			local b = benchTemplate:Clone()
			b.Name = "TownBench"
			b:PivotTo(cf * CFrame.new(0, 0.5, 0))
			for _, p in b:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
				end
			end
			b.Parent = parent
		else
			part(parent, "BenchSeat", cf * CFrame.new(0, 1.6, 0), Vector3.new(8, 0.5, 2.2), wood, Enum.Material.Wood)
			part(parent, "BenchBack", cf * CFrame.new(0, 2.7, 1.0), Vector3.new(8, 1.4, 0.4), wood, Enum.Material.Wood)
			part(parent, "BenchLegL", cf * CFrame.new(-3.2, 0.8, 0), Vector3.new(0.4, 1.6, 1.8), iron, Enum.Material.Metal)
			part(parent, "BenchLegR", cf * CFrame.new(3.2, 0.8, 0), Vector3.new(0.4, 1.6, 1.8), iron, Enum.Material.Metal)
		end
	end

	for _, angle in { 30, 90, 150, 210, 270, 330 } do
		local rad = math.rad(angle)
		local pos = pc + Vector3.new(math.cos(rad) * 29, 0, math.sin(rad) * 29)
		placeBench(plaza, CFrame.lookAt(pos, pc))
	end

	-- Two park benches inside the South-West Green Park pocket.
	if Town.Park then
		local pk = Town.Park.Center
		placeBench(plaza, CFrame.lookAt(pk + Vector3.new(0, 0, -18), pk))
		placeBench(plaza, CFrame.lookAt(pk + Vector3.new(0, 0, 18), pk))
	end

	-- Town Notice Board on the north-east edge of the plaza.
	local boardCf = CFrame.lookAt(pc + Vector3.new(34, 0, 34), pc)
	part(plaza, "BoardPostL", boardCf * CFrame.new(-4, 4, 0), Vector3.new(0.7, 8, 0.7), wood, Enum.Material.Wood)
	part(plaza, "BoardPostR", boardCf * CFrame.new(4, 4, 0), Vector3.new(0.7, 8, 0.7), wood, Enum.Material.Wood)
	part(plaza, "BoardFrame", boardCf * CFrame.new(0, 5.2, 0), Vector3.new(8.2, 4.6, 0.5), Color3.fromRGB(142, 102, 66), Enum.Material.Wood)
	part(plaza, "BoardRoof", boardCf * CFrame.new(0, 7.9, 0), Vector3.new(9.4, 0.7, 2.2), Color3.fromRGB(76, 86, 102), Enum.Material.Slate)
end

-- Walkable Multi-Gable Town Hall & Great Hall (built-in terrace, stairs, open double doors, and interior) ---
local function buildTownHall()
	local h = Town.TownHall
	local hall = Instance.new("Folder")
	hall.Name = "TownHall"
	hall.Parent = folder

	local townModels = ServerStorage:FindFirstChild("TownModels")
	local template = townModels and townModels:FindFirstChild(h.Model)
	if template then
		local copy = template:Clone()
		copy.Name = "TownHallBuilding"
		if h.Scale and h.Scale ~= 1 then
			copy:ScaleTo(copy:GetScale() * h.Scale)
		end
		local yaw = math.rad(h.YawDegrees or 0)
		copy:PivotTo(CFrame.new(h.Position + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, yaw, 0))
		for _, p in copy:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored = true
			end
		end
		copy.Parent = hall
	else
		warn(`[StarterTown] ServerStorage.TownModels.{h.Model} not found`)
	end
end

-- High-poly town houses (from ServerStorage.TownModels, front doors facing -Z via lookAlong) -------------
local function buildHouses()
	local housesFolder = Instance.new("Folder")
	housesFolder.Name = "TownHouses"
	housesFolder.Parent = folder

	local townModels = ServerStorage:FindFirstChild("TownModels")
	local models = ServerStorage:FindFirstChild("Models")
	local houseTemplates = models and models:FindFirstChild("houses")

	for i, spec in Town.Houses do
		local template = (townModels and townModels:FindFirstChild(spec.Model))
			or (houseTemplates and houseTemplates:FindFirstChild(spec.Model))
		if template then
			local copy = template:Clone()
			copy.Name = spec.Model .. "_" .. i
			local scale = spec.Scale or Town.HouseScale[spec.Model] or 1.0
			if scale ~= 1 then
				copy:ScaleTo(copy:GetScale() * scale)
			end
			local dir = (spec.Faces - spec.Position) * Vector3.new(1, 0, 1)
			if dir.Magnitude < 0.01 then
				dir = Vector3.new(0, 0, -1)
			end
			copy:PivotTo(CFrame.lookAlong(spec.Position + Vector3.new(0, 0.5 - Town.HouseSink, 0), dir))
			copy.Parent = housesFolder
			if i % 6 == 0 then
				task.wait() -- spread heavy high-poly house clones across a few frames so server boot stays smooth
			end
		else
			warn(`[StarterTown] House model {spec.Model} not found`)
		end
	end
end

-- West Quarter Market Stalls (high-poly stalls from ServerStorage.TownModels, sitting flush on cobblestone) ---
local function buildMarket()
	local market = Instance.new("Folder")
	market.Name = "MarketStalls"
	market.Parent = folder

	local townModels = ServerStorage:FindFirstChild("TownModels")
	local terrainRay = RaycastParams.new()
	terrainRay.FilterType = Enum.RaycastFilterType.Include
	terrainRay.FilterDescendantsInstances = { terrain }

	local wood = Color3.fromRGB(112, 74, 44)
	for i, stall in Town.MarketStalls do
		local hit = workspace:Raycast(Vector3.new(stall.Position.X, 40, stall.Position.Z), Vector3.new(0, -80, 0), terrainRay)
		local gY = hit and hit.Position.Y or 1.8
		local dir = if stall.Faces then (stall.Faces - stall.Position) * Vector3.new(1, 0, 1) else Vector3.new(0, 0, -1)
		if dir.Magnitude < 0.01 then
			dir = Vector3.new(0, 0, -1)
		end

		local template = townModels and stall.Model and townModels:FindFirstChild(stall.Model)
		if template then
			local copy = template:Clone()
			copy.Name = stall.Model .. "_" .. i
			copy:PivotTo(CFrame.lookAlong(Vector3.new(stall.Position.X, gY + 0.45, stall.Position.Z), dir))
			for _, p in copy:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
				end
			end
			copy.Parent = market
		else
			local cf = CFrame.lookAlong(Vector3.new(stall.Position.X, gY, stall.Position.Z), dir)
			part(market, "Counter_" .. i, cf * CFrame.new(0, 1.8, 0), Vector3.new(10, 3.6, 4.4), wood, Enum.Material.Wood)
			part(market, "Awning_" .. i, cf * CFrame.new(0, 9.2, 0), Vector3.new(11.2, 0.5, 6.2), stall.AwningColor or Color3.fromRGB(186, 62, 54), Enum.Material.Fabric)
		end
	end
end

-- East Quarter Training Yard + Combat Dummies ----------------------------------------------------------------
local function buildTrainingYard()
	local yard = Town.TrainingYard
	local yFolder = Instance.new("Folder")
	yFolder.Name = "TrainingYard"
	yFolder.Parent = folder

	local wood = Color3.fromRGB(102, 68, 42)
	local cx, cz = yard.Center.X, yard.Center.Z
	local hx, hz = yard.Size.X / 2, yard.Size.Z / 2

	-- Low fence around North, South, East edges (West edge stays open to the plaza).
	part(yFolder, "FenceN", CFrame.new(cx, 2, cz + hz), Vector3.new(yard.Size.X, 4, 1), wood, Enum.Material.Wood)
	part(yFolder, "FenceS", CFrame.new(cx, 2, cz - hz), Vector3.new(yard.Size.X, 4, 1), wood, Enum.Material.Wood)
	part(yFolder, "FenceE", CFrame.new(cx + hx, 2, cz), Vector3.new(1, 4, yard.Size.Z), wood, Enum.Material.Wood)

	-- Working Training Dummies: tagged WalkingMob so Combat.luau can hit them safely and show damage numbers.
	for i, pos in yard.Dummies do
		local dummy = Instance.new("Model")
		dummy.Name = "Training Dummy"
		dummy:SetAttribute("TrainingDummy", true)
		dummy:SetAttribute("Level", 1)

		local cf = CFrame.lookAt(pos, Vector3.new(cx - 20, pos.Y, pos.Z))
		local root = part(dummy, "HumanoidRootPart", cf * CFrame.new(0, 3.6, 0), Vector3.new(2.6, 4.8, 2.2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, true)
		root.Transparency = 1
		root.CollisionGroup = "Mobs"

		part(dummy, "Post", cf * CFrame.new(0, 2.6, 0), Vector3.new(0.7, 5.2, 0.7), wood, Enum.Material.Wood, false)
		part(dummy, "Crossbar", cf * CFrame.new(0, 4.4, 0), Vector3.new(4.2, 0.6, 0.6), wood, Enum.Material.Wood, false)
		part(dummy, "Torso", cf * CFrame.new(0, 3.8, 0), Vector3.new(2.2, 2.6, 1.5), Color3.fromRGB(206, 182, 134), Enum.Material.Fabric, false)
		local head = part(dummy, "Head", cf * CFrame.new(0, 5.8, 0), Vector3.new(1.5, 1.5, 1.5), Color3.fromRGB(206, 182, 134), Enum.Material.Fabric, false)
		head.Shape = Enum.PartType.Ball

		local humanoid = Instance.new("Humanoid")
		humanoid.MaxHealth = 1000
		humanoid.Health = 1000
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.Parent = dummy

		-- Auto-reset dummy HP 2.5s after the last hit so players can practice endlessly.
		local lastHit = 0
		humanoid.HealthChanged:Connect(function(hp)
			if hp < humanoid.MaxHealth then
				lastHit = os.clock()
				if hp <= 50 then
					humanoid.Health = humanoid.MaxHealth
				else
					local stamp = lastHit
					task.delay(2.5, function()
						if dummy.Parent and lastHit == stamp and humanoid.Health > 0 then
							humanoid.Health = humanoid.MaxHealth
						end
					end)
				end
			end
		end)

		dummy.PrimaryPart = root
		CollectionService:AddTag(dummy, "WalkingMob")
		dummy.Parent = yFolder
	end
end

-- Lantern Posts, Trees & Atmosphere --------------------------------------------------------------------------
local function buildProps()
	local props = Instance.new("Folder")
	props.Name = "TownProps"
	props.Parent = folder

	local iron = Color3.fromRGB(52, 54, 60)
	local glow = Color3.fromRGB(255, 206, 116)
	for _, pos in Town.Lanterns do
		part(props, "LampPost", CFrame.new(pos + Vector3.new(0, 5.5, 0)), Vector3.new(0.6, 11, 0.6), iron, Enum.Material.Metal)
		local lamp = part(props, "Lamp", CFrame.new(pos + Vector3.new(0, 11.4, 0)), Vector3.new(1.5, 1.8, 1.5), glow, Enum.Material.Neon, false)
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Range = 28
		light.Brightness = 1.6
		light.Parent = lamp
	end

	local models = ServerStorage:FindFirstChild("Models")
	local treeTemplate = models and models:FindFirstChild("Tree")
	if treeTemplate then
		local rng = Random.new(19)
		local stoneTones = {
			Color3.fromRGB(204, 200, 192),
			Color3.fromRGB(186, 182, 174),
			Color3.fromRGB(214, 210, 202),
			Color3.fromRGB(174, 170, 162),
		}

		local function inPark(pos)
			local pk = Town.Park
			if not pk then return false end
			return math.abs(pos.X - pk.Center.X) <= pk.Width / 2 and math.abs(pos.Z - pk.Center.Z) <= pk.Depth / 2
		end

		local terrainRay = RaycastParams.new()
		terrainRay.FilterType = Enum.RaycastFilterType.Include
		terrainRay.FilterDescendantsInstances = { terrain }
		local function surfaceY(x, z)
			local hit = workspace:Raycast(Vector3.new(x, 40, z), Vector3.new(0, -80, 0), terrainRay)
			return hit and hit.Position.Y or 2.0
		end

		-- Raised 4-course staggered circular cut-stone planter bed built ABOVE the terrain surface, filled with rich dirt.
		local function buildTreePlanter(pos, gY, radius)
			local planter = Instance.new("Model")
			planter.Name = "TreePlanter"
			local blocks = 18
			local courses = 4
			local courseH = 0.82 -- 4 courses = ~3.3 studs tall above the stone pavement!
			local chord = 2 * radius * math.sin(math.pi / blocks) + 0.24
			for row = 0, courses - 1 do
				local y = gY + (row + 0.5) * courseH - 0.1
				local isCap = row == courses - 1
				local r = if isCap then radius + 0.12 else radius
				local w = if isCap then chord + 0.18 else chord
				local depth = if isCap then 1.55 else 1.35
				local stagger = (row % 2) * (math.pi / blocks)
				for b = 1, blocks do
					local ang = (b / blocks) * math.pi * 2 + stagger
					local bx = pos.X + math.cos(ang) * r
					local bz = pos.Z + math.sin(ang) * r
					local cf = CFrame.lookAt(Vector3.new(bx, y, bz), Vector3.new(pos.X, y, pos.Z))
					local blk = part(planter, "PlanterStone", cf, Vector3.new(w, courseH - 0.06, depth), stoneTones[rng:NextInteger(1, #stoneTones)], Enum.Material.Slate, row <= 1)
					blk.CanTouch = false
					if row > 0 then blk.CanQuery = false end
				end
			end

			-- Raised rich dark-brown dirt bed sitting well above the stone pavement (up to gY + 2.85)
			local dirtTop = gY + courses * courseH - 0.45
			local dirtH = dirtTop - gY + 0.4
			local soil = part(planter, "PlanterSoil", CFrame.new(pos.X, gY + dirtH / 2 - 0.2, pos.Z) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(dirtH, (radius - 0.45) * 2, (radius - 0.45) * 2), Color3.fromRGB(86, 56, 36), Enum.Material.Ground, true)
			soil.Shape = Enum.PartType.Cylinder
			soil.CanTouch = false

			-- Organic mounded dark earth clods & mulch around the trunk so the soil has rich 3D dirt texture
			for m = 1, 8 do
				local ang = (m / 8) * math.pi * 2 + rng:NextNumber(-0.25, 0.25)
				local dist = rng:NextNumber(1.1, radius - 1.5)
				local clod = part(planter, "SoilMound", CFrame.new(pos.X + math.cos(ang) * dist, dirtTop - 0.1, pos.Z + math.sin(ang) * dist), Vector3.new(rng:NextNumber(2.0, 3.0), rng:NextNumber(0.6, 1.0), rng:NextNumber(2.0, 3.0)), Color3.fromRGB(72, 46, 28), Enum.Material.Ground, false)
				clod.Shape = Enum.PartType.Ball
				clod.CanTouch = false
				clod.CanQuery = false
			end

			-- Small green shrub/grass tufts on top of the raised dirt
			for t = 1, 6 do
				local ang = (t / 6) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
				local dist = rng:NextNumber(1.9, radius - 1.35)
				local tuft = part(planter, "GrassTuft", CFrame.new(pos.X + math.cos(ang) * dist, dirtTop + 0.35, pos.Z + math.sin(ang) * dist), Vector3.new(rng:NextNumber(1.3, 2.0), rng:NextNumber(0.9, 1.4), rng:NextNumber(1.3, 2.0)), Town.Trees.Leaves[rng:NextInteger(1, #Town.Trees.Leaves)], Enum.Material.Grass, false)
				tuft.Shape = Enum.PartType.Ball
				tuft.CanTouch = false
				tuft.CanQuery = false
			end
			planter.Parent = props
			return dirtTop
		end

		for _, pos in Town.Trees.Spots do
			local gY = surfaceY(pos.X, pos.Z)
			local onGrass = inPark(pos)
			local rootSurfaceY = gY
			if not onGrass then
				rootSurfaceY = buildTreePlanter(pos, gY, 5.4)
			end

			local tree = treeTemplate:Clone()
			local s = rng:NextNumber(Town.Trees.Scale[1], Town.Trees.Scale[2])
			tree:ScaleTo(tree:GetScale() * s)
			local leafColor = Town.Trees.Leaves[rng:NextInteger(1, #Town.Trees.Leaves)]
			for _, p in tree:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
					if string.find(string.lower(p.Name), "trunk") or string.find(string.lower(p.Name), "bark") then
						p.Color = Town.Trees.TrunkColor
						p.Material = Enum.Material.Wood
					else
						p.Color = leafColor
						p.Material = Enum.Material.Grass
					end
				end
			end
			tree:PivotTo(CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
			local box, size = tree:GetBoundingBox()
			tree:PivotTo(tree:GetPivot() + Vector3.new(0, rootSurfaceY - (box.Position.Y - size.Y / 2) - 0.5, 0))
			tree.Parent = props
		end
	end

	local haze = Town.Haze
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = haze.Density
	atmosphere.Offset = haze.Offset
	atmosphere.Color = haze.Color
	atmosphere.Decay = haze.Decay
	atmosphere.Glare = haze.Glare
	atmosphere.Haze = haze.Haze
	atmosphere.Parent = Lighting
end

buildGround()
placeSpawn()
task.wait(0.8) -- let terrain settle
buildWalls()
buildGate("South", Town.Gates.South)
buildGate("North", Town.Gates.North)
buildPlaza()
buildTownHall()
buildHouses()
buildMarket()
buildTrainingYard()
buildProps()

print(`[Town] {Town.Name} built: plaza, Town Hall & Clock Tower, 2 gates, market, and training yard`)

return true
