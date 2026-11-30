-- Draws arrows, spells and their landings for everyone's attacks, as the server announces them, and your bow as you draw
-- it. Looks only.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Projectiles"))
local Effects = require(script.Parent.Effects)
local FireballVFX = require(ReplicatedStorage.Shared:WaitForChild("FireballVFX"))
local Sounds = require(script.Parent.Sounds)

local rng = Random.new()
local flying = {} -- [shot id] = { model, look, connection }
local endDraw -- puts the bow string back, while one is being drawn

local Projectiles = {}

local function part(parent, size, color, material, shape, class)
	local p = Instance.new(class or "Part")
	if shape then
		p.Shape = shape
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

local function trail(on, width, color, seconds)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, width / 2, 0), Vector3.new(0, -width / 2, 0)
	a.Parent, b.Parent = on, on
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = a, b
	t.Color = ColorSequence.new(color)
	t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
	t.Lifetime = seconds
	t.LightEmission = 0.8
	t.FaceCamera = true
	t.Parent = on
	return t, a, b
end

-- A light and drifting sparks around a magic shot.
local function shine(on, color, size)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = size * 8
	light.Brightness = 2
	light.Parent = on
	local sparks = Instance.new("ParticleEmitter")
	sparks.Color = ColorSequence.new(color)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.5), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.2, 0.45)
	sparks.Speed = NumberRange.new(0, 3)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Rate = 60
	sparks.Parent = on
end

-- One of a look's hand-made meshes, or nil if the look has none (or they are missing).
local function meshOf(look, name)
	local folder = look.Meshes and ReplicatedStorage:FindFirstChild(look.Meshes)
	return folder and folder:FindFirstChild(name)
end

-- A model whose pivot points along -Z: a round shaft, a pointed head, three feathers and a nock. `bare` leaves out the
-- trail and shine, for the many arrows of a rain.
local function arrow(look, bare)
	local model = Instance.new("Model")
	local s, length = look.Scale or 1, look.Length
	local function add(size, at, color, material, shape, class)
		local p = part(model, size, color, material, shape, class)
		p.CFrame = at
		return p
	end

	local root = add(Vector3.one * 0.05, CFrame.identity, look.Color, Enum.Material.Wood) -- unseen: the model's pivot
	root.Transparency = 1
	model.PrimaryPart = root

	if look.Parts and meshOf(look, look.Parts[1]) then -- the hand-made arrow, placed as saved around the same pivot
		for _, name in look.Parts do
			local source = meshOf(look, name)
			local p = source:Clone()
			p.Size = source.Size * s
			p.CFrame = source.CFrame.Rotation + source.Position * s
			p.Parent = model
		end
		return model
	end

	local lengthwise = CFrame.Angles(0, math.pi / 2, 0) -- a cylinder's length is its X axis
	add(Vector3.new(length, 0.12 * s, 0.12 * s), lengthwise, look.Color, Enum.Material.Wood, Enum.PartType.Cylinder)
	add(Vector3.new(0.14, 0.18 * s, 0.18 * s), CFrame.new(0, 0, length / 2) * lengthwise, Color3.fromRGB(60, 42, 30), Enum.Material.Wood, Enum.PartType.Cylinder)

	local shining = look.Glow and Enum.Material.Neon

	-- the head: two crossed blades, each made of two wedges that meet in a point
	local point = Vector3.new(0.05 * s, 0.2 * s, 0.7 * s)
	for quarter = 0, 3 do
		local at = CFrame.Angles(0, 0, quarter * math.pi / 2) * CFrame.new(0, point.Y / 2, -(length + point.Z) / 2)
		add(point, at, look.Head, shining or Enum.Material.Metal, nil, "WedgePart")
	end

	-- feathers rise toward the back
	local feather = Vector3.new(0.04 * s, 0.24 * s, 0.8 * s)
	for third = 0, 2 do
		local at = CFrame.Angles(0, 0, third * math.pi * 2 / 3) * CFrame.new(0, 0.05 * s + feather.Y / 2, (length - feather.Z) / 2 - 0.12)
		add(feather, at, look.Feather, shining or Enum.Material.SmoothPlastic, nil, "WedgePart")
	end

	if not bare then
		-- a streak behind the tail that narrows to nothing; a shining arrow has a white core inside a wide one
		local streaks = if look.Glow
			then { { 1.3, look.Trail, 0.28 }, { 0.4, Color3.new(1, 1, 1), 0.18 } }
			else { { 0.28, look.Trail, 0.16 } }
		for _, streak in streaks do
			local t, a, b = trail(root, streak[1], streak[2], streak[3])
			a.Position += Vector3.new(0, 0, length / 2)
			b.Position += Vector3.new(0, 0, length / 2)
			t.WidthScale = NumberSequence.new(1, 0)
		end
		if look.Glow then
			shine(root, look.Trail, 0.8)
		end
	end
	return model
end

local function orb(look)
	local model = Instance.new("Model")
	local ball = part(model, Vector3.one * look.Size, look.Color, Enum.Material.Neon, Enum.PartType.Ball)
	shine(ball, look.Color, look.Size)
	model.PrimaryPart = ball
	trail(ball, look.Size * 0.8, look.Color, 0.2)
	return model
end

-- The glowing part at the top of the shooter's wand, if they hold one.
local function wandTip(character)
	local weapon = character and character:FindFirstChild("WeaponVisual")
	return weapon and weapon:FindFirstChild("Wand_Crystal")
end

local function charge(shooter, lookName, seconds)
	local look = Config[lookName]
	local tip = wandTip(shooter)
	if look and look.Kind == "Fireball" and tip then
		local gathering = FireballVFX.charge(tip, { glow = look.Glow, scale = look.Scale, chargeTime = seconds })
		task.delay(seconds, gathering.Release, gathering)
	end
end

-- The wind behind a hand-made arrow: it grows out of the arrow as it flies (never reaching back past the bow) and spins.
local function stretchStreak(streak, source, scale, traveled, age, pivot)
	local k = math.clamp(traveled / (source.Size.Z * scale), 0.05, 1)
	local stretch = Vector3.new(scale, scale, scale * k)
	streak.Size = source.Size * stretch
	streak.CFrame = pivot * CFrame.Angles(0, 0, age * 14) * CFrame.new(source.Position * stretch) * source.CFrame.Rotation
end

local function glowing(source, look)
	local p = source:Clone()
	p.Material = Enum.Material.Neon
	p.Color = look.MagicColor
	p.Transparency = 0.15
	return p
end

-- The burst where a hand-made arrow strikes: it opens back toward the shooter, swells and fades.
local function impact(look, source, position, direction)
	local base = CFrame.lookAlong(position - direction, direction) * CFrame.Angles(math.pi / 2, 0, 0) -- its up faces back
	local p = glowing(source, look)
	local function at(factor)
		return base * CFrame.new(source.Position * factor) * source.CFrame.Rotation
	end
	p.Size, p.CFrame = source.Size * 0.6, at(0.6)
	p.Parent = workspace
	local grown = look.Scale * 2
	TweenService:Create(p, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = source.Size * grown, CFrame = at(grown), Transparency = 1 }):Play()
	Debris:AddItem(p, 0.3)
end

-- While the right hand has the string: the string bends back to that hand and an arrow lies from it across the bow.
function Projectiles.Draw(character, draw, speed, lookName)
	local weapon = character:FindFirstChild("WeaponVisual")
	local rest = weapon and weapon:FindFirstChild("Bow_String")
	local bowHand, drawHand = character:FindFirstChild("LeftHand"), character:FindFirstChild("RightHand")
	if not (rest and bowHand and drawHand) then
		return
	end
	task.delay(draw.From / speed, function()
		if endDraw then
			endDraw()
		end
		local own = Config[lookName or ""] -- a skill's own arrow, if its look is one
		local look = if own and own.Kind == "Arrow" then own else Config[draw.Look or "Arrow"]
		local model = arrow(look, true)
		local halves = {}
		for i = 1, 2 do
			halves[i] = part(model, Vector3.one * 0.05, Color3.fromRGB(230, 228, 220), Enum.Material.SmoothPlastic)
		end
		local ends = os.clock() + (draw.To - draw.From) / speed
		local connection
		local function finish()
			connection:Disconnect()
			model:Destroy()
			rest.LocalTransparencyModifier = 0
			endDraw = nil
		end
		local function follow()
			if os.clock() >= ends or not (rest.Parent and drawHand.Parent) then
				finish()
				return
			end
			local nock = drawHand.Position
			local along = bowHand.Position - nock
			if along.Magnitude > 0.1 then
				model:PivotTo(CFrame.lookAlong(nock + along.Unit * look.Length / 2, along))
			end
			for i, half in halves do -- from each end of the string to the hand
				local tip = rest.CFrame * Vector3.new(0, rest.Size.Y / 2 * (if i == 1 then 1 else -1), 0)
				half.Size = Vector3.new(0.05, 0.05, (nock - tip).Magnitude)
				half.CFrame = CFrame.lookAt((nock + tip) / 2, nock)
			end
		end
		endDraw = finish
		connection = RunService.RenderStepped:Connect(follow)
		rest.LocalTransparencyModifier = 1
		model.Parent = workspace
		follow()
	end)
end

local function fire(id, lookName, start, direction, speed, range, shooter)
	local look = Config[lookName]
	if not look then
		return
	end
	if look.Kind == "Fireball" then
		-- thrown from the wand tip toward where the server's shot ends; the server alone decides what it hits, so the effect
		-- is told to ignore everything and is stopped by the "Stop" message
		local tip = wandTip(shooter)
		local from = if tip then tip.Position else start + direction * 2
		local to = start + direction * range
		flying[id] = {
			look = look,
			flight = FireballVFX.launch(from, to - from, {
				color = look.Color,
				glow = look.Glow,
				scale = look.Scale,
				speed = speed,
				range = (to - from).Magnitude,
				ignore = { workspace },
				explodeAtRange = false,
			}),
		}
		return
	end
	local streakSource = look.Streak and meshOf(look, look.Streak)
	local model = if look.Kind == "Orb" then orb(look) else arrow(look, streakSource ~= nil) -- the wind replaces the trail
	-- The server's shot runs from your middle. An arrow is drawn from the bow instead, toward the same far end.
	local origin, path, reach = start + direction * 2, direction, math.max(range - 2, 0)
	local weapon = shooter and shooter:FindFirstChild("WeaponVisual")
	local bowHand = weapon and weapon:FindFirstChild("Bow_String") and shooter:FindFirstChild("LeftHand")
	if bowHand then
		origin = bowHand.Position + direction * (look.Length or 0) * 0.3
		local toEnd = start + direction * range - origin
		path, reach = toEnd.Unit, toEnd.Magnitude
	end
	local from = CFrame.lookAlong(origin, path)
	model:PivotTo(from)
	model.Parent = workspace
	if look.Kind == "Arrow" and look.Glow then
		Effects.Flash(from.Position, 3.5, look.Trail) -- the snap of a heavy shot leaving the bow
	end
	local startedAt = os.clock()
	local shot = { model = model, look = look, direction = path }
	flying[id] = shot
	if streakSource then
		shot.streak = glowing(streakSource, look)
		stretchStreak(shot.streak, streakSource, look.Scale, 0, 0, from)
		shot.streak.Parent = model
	end
	shot.connection = RunService.RenderStepped:Connect(function()
		local age = os.clock() - startedAt
		local traveled = math.min(speed * age, reach)
		model:PivotTo(from + path * traveled)
		if shot.streak then
			stretchStreak(shot.streak, streakSource, look.Scale, traveled, age, from + path * traveled)
		end
		if speed * (os.clock() - startedAt) > range + speed then -- the stop message never came
			shot.connection:Disconnect()
			model:Destroy()
			flying[id] = nil
		end
	end)
end

-- A burst of light, sparks and a ring.
local function burst(position, radius, color)
	Effects.Flash(position, radius * 1.5, color)
	Effects.Ring(position - Vector3.new(0, 2, 0), radius * 2, 0.45)
	Effects.Sparks(position, Vector3.yAxis, { Count = math.floor(radius * 4), Color = color, Speed = radius * 4, Size = 0.7, Lifetime = 0.5, Spread = 180, Gravity = 50 })
end

-- A sound at a spot in the world.
local function soundAt(cue, position)
	local anchor = part(workspace, Vector3.one, Color3.new(), Enum.Material.SmoothPlastic)
	anchor.Transparency = 1
	anchor.Position = position
	Sounds.Play(cue, anchor)
	Debris:AddItem(anchor, 3)
end

local function stop(id, position, radius, touched)
	local shot = flying[id]
	if not shot then
		return
	end
	flying[id] = nil
	local look = shot.look
	if shot.flight then
		shot.flight:Cancel()
	else
		shot.connection:Disconnect()
		if shot.streak then -- the wind lingers a moment
			shot.streak.Parent = workspace
			TweenService:Create(shot.streak, TweenInfo.new(0.15), { Transparency = 1 }):Play()
			Debris:AddItem(shot.streak, 0.2)
		end
		shot.model:Destroy()
	end
	if not touched then
		return -- it ran out of range in the open air
	end
	if shot.flight then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { workspace.Terrain }
		local ground = workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -9, 0), params)
		FireballVFX.explode(if ground then ground.Position else position, { color = look.Color, scale = look.BlastScale })
		if (workspace.CurrentCamera.CFrame.Position - position).Magnitude < 80 then
			Effects.Shake(0.5, 0.2) -- the jolt of the hit
		end
	elseif radius or look.Burst then
		burst(position, radius or look.Burst, look.Color)
	elseif look.Kind == "Arrow" then -- splinters thrown back from where it struck
		Effects.Sparks(position, -shot.direction, { Count = if look.Glow then 26 else 10, Color = look.Trail, Speed = 24, Size = 0.35 * (look.Scale or 1), Lifetime = 0.3, Spread = 55, Gravity = 40 })
		if look.Glow then
			Effects.Flash(position, 5, look.Trail)
		end
		local burstSource = look.Impact and meshOf(look, look.Impact)
		if burstSource then
			impact(look, burstSource, position, shot.direction)
		end
	end
	if look.Cue then
		soundAt(look.Cue, position)
	end
end

local function area(lookName, position, radius, delay, hits, interval)
	local look = Config[lookName]
	if not look then
		return
	end
	-- a faint circle on the ground shows where it will land
	local disc = part(workspace, Vector3.new(0.15, radius * 2, radius * 2), look.Color, Enum.Material.Neon, Enum.PartType.Cylinder)
	disc.CFrame = CFrame.new(position + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	disc.Transparency = 1
	TweenService:Create(disc, TweenInfo.new(0.25), { Transparency = 0.75 }):Play()
	local ends = delay + (hits - 1) * interval + 0.1
	task.delay(ends, function()
		TweenService:Create(disc, TweenInfo.new(0.3), { Transparency = 1 }):Play()
	end)
	Debris:AddItem(disc, ends + 0.4)

	if look.Kind == "Meteor" then
		task.delay(math.max(delay - look.FallSeconds, 0), function()
			local rock = part(workspace, Vector3.one * look.Size, look.Color, Enum.Material.Neon, Enum.PartType.Ball)
			rock.Position = position + Vector3.new(look.Height * 0.4, look.Height, 0)
			local flames = Instance.new("ParticleEmitter")
			flames.Texture = "rbxasset://textures/particles/fire_main.dds"
			flames.Color = ColorSequence.new(look.Color)
			flames.LightEmission = 1
			flames.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, look.Size), NumberSequenceKeypoint.new(1, 0) })
			flames.Lifetime = NumberRange.new(0.3, 0.6)
			flames.Speed = NumberRange.new(1, 4)
			flames.Rate = 80
			flames.Parent = rock
			trail(rock, look.Size * 0.9, look.Color, 0.35)
			TweenService:Create(rock, TweenInfo.new(look.FallSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = position + Vector3.new(0, look.Size * 0.3, 0) }):Play()
			task.delay(look.FallSeconds, function()
				burst(rock.Position, radius, look.Color)
				Effects.Cracks(position, 12, radius, look.Color)
				local camera = workspace.CurrentCamera
				if (camera.CFrame.Position - position).Magnitude < 90 then
					Effects.Shake(0.9, 0.4)
				end
				Sounds.Play(look.Cue, rock)
				rock.Transparency = 1
				flames.Enabled = false
				Debris:AddItem(rock, 3)
			end)
		end)
		return
	end

	for i = 1, hits do -- a shower of arrows landing with each hit
		task.delay(math.max(delay + (i - 1) * interval - look.FallSeconds, 0), function()
			for n = 1, look.PerHit do
				local angle, distance = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * radius
				local landing = position + Vector3.new(math.cos(angle) * distance, 0.8, math.sin(angle) * distance)
				local lean = Vector3.new(0.25, 1, 0).Unit
				local falling = arrow(look.Arrow, true)
				local root = falling.PrimaryPart
				falling:PivotTo(CFrame.lookAlong(landing + lean * look.Height, -lean))
				for _, p in falling:GetChildren() do -- welded to the root, so one tween moves the whole arrow
					if p ~= root then
						local weld = Instance.new("WeldConstraint")
						weld.Part0, weld.Part1, weld.Parent = root, p, p
						p.Anchored = false
					end
				end
				falling.Parent = workspace
				local down = root.CFrame - lean * (look.Height - 0.8) -- stops with the point just in the ground
				local fall = TweenService:Create(root, TweenInfo.new(look.FallSeconds * rng:NextNumber(0.85, 1.15), Enum.EasingStyle.Linear), { CFrame = down })
				fall:Play()
				fall.Completed:Once(function()
					if n % 4 == 0 then
						Effects.Puff(landing, 1.5)
					end
					for _, p in falling:GetChildren() do
						if p ~= root then
							TweenService:Create(p, TweenInfo.new(0.35), { Transparency = 1 }):Play()
						end
					end
				end)
				Debris:AddItem(falling, 1.2)
			end
			task.delay(look.FallSeconds, Sounds.Play, look.Cue, disc)
		end)
	end
end

task.spawn(function()
	ReplicatedStorage:WaitForChild("Projectile", math.huge).OnClientEvent:Connect(function(what, ...)
		if what == "Charge" then
			charge(...)
		elseif what == "Fire" then
			fire(...)
		elseif what == "Stop" then
			stop(...)
		elseif what == "Area" then
			area(...)
		end
	end)
end)

return Projectiles
