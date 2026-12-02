-- Shift-to-sprint: hold Left/Right Shift to ask the server for SprintSpeed and switch to an energetic forward-leaning run cycle.
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Sprint"))
local sprintRemote = ReplicatedStorage:WaitForChild("Sprint")
local player = Players.LocalPlayer

local PART_OF = {
	Root = "LowerTorso",
	Waist = "UpperTorso",
	Neck = "Head",
	LeftShoulder = "LeftUpperArm",
	RightShoulder = "RightUpperArm",
	LeftElbow = "LeftLowerArm",
	RightElbow = "RightLowerArm",
	LeftHip = "LeftUpperLeg",
	RightHip = "RightUpperLeg",
	LeftKnee = "LeftLowerLeg",
	RightKnee = "RightLowerLeg",
}
local JOINT_OF = {}
for joint, part in PART_OF do
	JOINT_OF[part] = joint
end

local function node(name, ...)
	return { name = name, children = { ... } }
end
local TREE = node(
	"HumanoidRootPart",
	node(
		"LowerTorso",
		node("UpperTorso", node("Head"), node("LeftUpperArm", node("LeftLowerArm")), node("RightUpperArm", node("RightLowerArm"))),
		node("LeftUpperLeg", node("LeftLowerLeg")),
		node("RightUpperLeg", node("RightLowerLeg"))
	)
)

-- Looping 4-beat athletic forward-leaning sprint cycle (R15).
local V = Vector3.new
local KEYS = {
	{
		T = 0.00,
		Shift = V(0, 0.25, 0),
		Pose = {
			Root = V(-14, 0, 0),
			Waist = V(-24, -14, 0),
			Neck = V(24, 10, 0),
			LeftShoulder = V(72, 0, -12),
			LeftElbow = V(106, 0, 0),
			RightShoulder = V(-64, 0, 12),
			RightElbow = V(96, 0, 0),
			LeftHip = V(-56, 0, 0),
			LeftKnee = V(-32, 0, 0),
			RightHip = V(72, 0, 0),
			RightKnee = V(-68, 0, 0),
		},
	},
	{
		T = 0.15,
		Shift = V(0, -0.35, 0),
		Pose = {
			Root = V(-16, 0, 0),
			Waist = V(-26, 0, 0),
			Neck = V(26, 0, 0),
			LeftShoulder = V(6, 0, -14),
			LeftElbow = V(108, 0, 0),
			RightShoulder = V(6, 0, 14),
			RightElbow = V(108, 0, 0),
			LeftHip = V(14, 0, 0),
			LeftKnee = V(-88, 0, 0),
			RightHip = V(10, 0, 0),
			RightKnee = V(-20, 0, 0),
		},
	},
	{
		T = 0.30,
		Shift = V(0, 0.25, 0),
		Pose = {
			Root = V(-14, 0, 0),
			Waist = V(-24, 14, 0),
			Neck = V(24, -10, 0),
			LeftShoulder = V(-64, 0, -12),
			LeftElbow = V(96, 0, 0),
			RightShoulder = V(72, 0, 12),
			RightElbow = V(106, 0, 0),
			LeftHip = V(72, 0, 0),
			LeftKnee = V(-68, 0, 0),
			RightHip = V(-56, 0, 0),
			RightKnee = V(-32, 0, 0),
		},
	},
	{
		T = 0.45,
		Shift = V(0, -0.35, 0),
		Pose = {
			Root = V(-16, 0, 0),
			Waist = V(-26, 0, 0),
			Neck = V(26, 0, 0),
			LeftShoulder = V(6, 0, -14),
			LeftElbow = V(108, 0, 0),
			RightShoulder = V(6, 0, 14),
			RightElbow = V(108, 0, 0),
			LeftHip = V(10, 0, 0),
			LeftKnee = V(-20, 0, 0),
			RightHip = V(14, 0, 0),
			RightKnee = V(-88, 0, 0),
		},
	},
}

local function buildSprintSequence()
	local seq = Instance.new("KeyframeSequence")
	seq.Loop = true
	seq.Priority = Enum.AnimationPriority.Action

	local duration = 0.60
	local step = 0.025
	local function sampleAt(t)
		local n = #KEYS
		for idx = 1, n do
			local a = KEYS[idx]
			local b = KEYS[if idx == n then 1 else idx + 1]
			local tA = a.T
			local tB = if idx == n then duration else b.T
			if t <= tB then
				local alpha = math.clamp((t - tA) / math.max(tB - tA, 1e-4), 0, 1)
				local pose = {}
				for joint in PART_OF do
					pose[joint] = (a.Pose[joint] or Vector3.zero):Lerp(b.Pose[joint] or Vector3.zero, alpha)
				end
				return pose, a.Shift:Lerp(b.Shift, alpha)
			end
		end
		return KEYS[1].Pose, KEYS[1].Shift
	end

	for i = 0, math.ceil(duration / step) do
		local t = math.min(i * step, duration)
		local pose, shift = sampleAt(t)
		local kf = Instance.new("Keyframe")
		kf.Time = t
		local function add(item, parent)
			local p = Instance.new("Pose")
			p.Name = item.name
			local v = pose[JOINT_OF[item.name]]
			if v then
				p.CFrame = CFrame.Angles(math.rad(v.X), math.rad(v.Y), math.rad(v.Z))
			end
			if item.name == "LowerTorso" then
				p.CFrame = CFrame.new(shift) * p.CFrame
			end
			p.Parent = parent
			for _, child in item.children do
				add(child, p)
			end
		end
		add(TREE, kf)
		kf.Parent = seq
	end
	return seq
end

local sprintAnimId
local cachedAnimator, sprintTrack
local wantSprint = false
local baseFov = 70
local fovApplied = false

local function getTrack(humanoid)
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end
	if cachedAnimator ~= animator then
		cachedAnimator = animator
		if not sprintAnimId then
			sprintAnimId = KeyframeSequenceProvider:RegisterKeyframeSequence(buildSprintSequence())
		end
		local anim = Instance.new("Animation")
		anim.AnimationId = sprintAnimId
		sprintTrack = animator:LoadAnimation(anim)
		sprintTrack.Priority = Enum.AnimationPriority.Action
		sprintTrack.Looped = true
	end
	return sprintTrack
end

local function isSprintKey(code)
	for _, k in Config.Keys do
		if k == code then
			return true
		end
	end
	return false
end

local function setSprinting(on)
	if wantSprint == on then
		return
	end
	wantSprint = on
	sprintRemote:FireServer(wantSprint)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and isSprintKey(input.KeyCode) then
		setSprinting(true)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if isSprintKey(input.KeyCode) then
		-- Keep sprinting if the other Shift key is still held.
		local stillHeld = false
		for _, k in Config.Keys do
			if UserInputService:IsKeyDown(k) then
				stillHeld = true
				break
			end
		end
		if not stillHeld then
			setSprinting(false)
		end
	end
end)

UserInputService.WindowFocusReleased:Connect(function()
	setSprinting(false)
end)

player.CharacterAdded:Connect(function()
	cachedAnimator = nil
	sprintTrack = nil
	if wantSprint then
		task.defer(function()
			sprintRemote:FireServer(true)
		end)
	end
end)

local function setFov(sprinting)
	local camera = workspace.CurrentCamera
	if not camera or fovApplied == sprinting then
		return
	end
	fovApplied = sprinting
	if sprinting then
		baseFov = camera.FieldOfView
		TweenService:Create(camera, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FieldOfView = baseFov + Config.FovIncrease,
		}):Play()
	else
		TweenService:Create(camera, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			FieldOfView = baseFov,
		}):Play()
	end
end

RunService.Heartbeat:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local moving = humanoid ~= nil
		and humanoid.Health > 0
		and not humanoid.Sit
		and humanoid.MoveDirection.Magnitude > 0.1
		and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall
		and humanoid:GetState() ~= Enum.HumanoidStateType.Jumping

	local active = wantSprint and moving
	local track = getTrack(humanoid)
	if track then
		if active and not track.IsPlaying then
			track:Play(Config.FadeSeconds)
			track:AdjustSpeed(Config.AnimationSpeed)
		elseif not active and track.IsPlaying then
			track:Stop(Config.FadeSeconds)
		end
	end
	setFov(active)
end)

return true
