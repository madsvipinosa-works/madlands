-- Subtle medieval-fantasy guiding light line laid flush on the ground toward your next objective. Looks only.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Style = require(Config:WaitForChild("Guide"))
local zone = require(Config:WaitForChild("Zones")).OutsideZone1

local player = Players.LocalPlayer

-- The way through OutsideZone1, from the head of the village lane to the gate.
local spine = {}
for i = #zone.Village.Lane, 1, -1 do
	table.insert(spine, zone.Village.Lane[i])
end
for _, point in zone.Trail.Waypoints do
	table.insert(spine, point)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function nearest(point)
	local best, bestDistance = 1, math.huge
	for i, p in spine do
		local d = (p - point).Magnitude
		if d < bestDistance then
			best, bestDistance = i, d
		end
	end
	return best
end

local function route(from, to)
	if workspace:GetAttribute("CurrentZone") == "StarterTown" or (to - from).Magnitude <= Style.DirectWithin then
		return { from, to }
	end
	local i, j = nearest(from), nearest(to)
	local step = if j >= i then 1 else -1
	while i ~= j and (spine[i + step] - from).Magnitude < (spine[i + step] - spine[i]).Magnitude do
		i += step
	end
	while i ~= j and (spine[j - step] - to).Magnitude < (spine[j - step] - spine[j]).Magnitude do
		j -= step
	end
	local points = { from }
	for k = i, j, step do
		table.insert(points, spine[k])
	end
	table.insert(points, to)
	return points
end

local folder = Instance.new("Folder")
folder.Name = "GuideLightLine"
folder.Parent = workspace

local segments = {}
local function makeStrip(name, color)
	local strip = Instance.new("Part")
	strip.Name = name
	strip.Anchored = true
	strip.CanCollide = false
	strip.CanQuery = false
	strip.CanTouch = false
	strip.CastShadow = false
	strip.Material = Enum.Material.Neon
	strip.Color = color
	strip.Transparency = 1
	strip.Size = Vector3.new(1, 0.04, 1)
	strip.Parent = folder
	return strip
end

for i = 1, Style.MaxSegments do
	segments[i] = {
		core = makeStrip("Core_" .. i, Style.Color),
		aura = makeStrip("Aura_" .. i, Style.AuraColor),
	}
end

local terrain = RaycastParams.new()
terrain.FilterType = Enum.RaycastFilterType.Include
terrain.FilterDescendantsInstances = { workspace.Terrain }

local goal -- function(from) -> position, hideWithin; or nil

local Guide = {}

function Guide.SetGoal(fn)
	goal = fn
end

local function samplePath(points, dist)
	local walked = 0
	for i = 2, #points do
		local seg = points[i] - points[i - 1]
		local len = seg.Magnitude
		if walked + len >= dist or i == #points then
			local alpha = if len > 1e-4 then math.clamp((dist - walked) / len, 0, 1) else 1
			return points[i - 1] + seg * alpha
		end
		walked += len
	end
	return points[#points]
end

local function groundAt(pos2d, refY)
	local hit = workspace:Raycast(Vector3.new(pos2d.X, refY + 40, pos2d.Z), Vector3.new(0, -100, 0), terrain)
	if not hit then
		return nil
	end
	local grassy = hit.Material == Enum.Material.Grass or hit.Material == Enum.Material.LeafyGrass
	return hit.Position + Vector3.new(0, if grassy then Style.HeightOnGrass else Style.HeightOnPath, 0)
end

RunService.RenderStepped:Connect(function()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local target, hideWithin
	if goal and root then
		target, hideWithin = goal(flat(root.Position))
	end

	local points
	if target and (flat(target) - flat(root.Position)).Magnitude > hideWithin then
		points = route(flat(root.Position), flat(target))
	end

	local nodePos = {}
	if points then
		local total = 0
		for i = 2, #points do
			total += (points[i] - points[i - 1]).Magnitude
		end
		local dist = Style.StartAhead
		local count = 0
		while count <= Style.MaxSegments and dist <= total - 2 do
			local pt = groundAt(samplePath(points, dist), root.Position.Y)
			if pt and (#nodePos == 0 or (pt - nodePos[#nodePos]).Magnitude > 0.4) then
				count += 1
				nodePos[count] = pt
			end
			dist += Style.SegmentLength
		end
	end

	local activeSegs = math.max(0, #nodePos - 1)
	local pulsePos = (os.clock() * Style.Speed) % math.max(activeSegs * Style.SegmentLength, 1)

	for i, seg in segments do
		if i <= activeSegs then
			local a, b = nodePos[i], nodePos[i + 1]
			local span = (b - a).Magnitude
			local mid = (a + b) / 2
			local cf = CFrame.lookAt(mid, b)

			-- Soft fade at player end & far end + subtle warm medieval shimmer gliding forward
			local endFade = 0
			if i <= 2 then
				endFade = (3 - i) * 0.25
			elseif i >= activeSegs - 2 then
				endFade = (3 - (activeSegs - i)) * 0.22
			end
			local segDist = (i - 0.5) * Style.SegmentLength
			local shimmer = math.exp(-((segDist - pulsePos) / 7) ^ 2) * 0.22

			seg.core.Size = Vector3.new(Style.CoreWidth, 0.04, span + 0.12)
			seg.core.CFrame = cf
			seg.core.Transparency = math.clamp(0.46 + endFade - shimmer, 0.22, 0.94)

			seg.aura.Size = Vector3.new(Style.AuraWidth, 0.02, span + 0.18)
			seg.aura.CFrame = cf * CFrame.new(0, -0.01, 0)
			seg.aura.Transparency = math.clamp(0.76 + endFade * 0.5 - shimmer * 0.5, 0.58, 0.98)
		else
			seg.core.Transparency = 1
			seg.aura.Transparency = 1
		end
	end
end)

return Guide
