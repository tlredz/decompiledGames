local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FrenzyPointConfig = require(ReplicatedStorage.Shared.FrenzyPointConfig)
local FrenzyPointTrack = require(script.Parent.FrenzyPointTrack)
local v = {
	Torso = "UpperTorso",
	["Right Arm"] = "RightUpperArm",
	["Left Arm"] = "LeftUpperArm",
	Head = "Head"
}

local function rotation(list) -- 2 equivalent calls inferred from this helper
	return CFrame.Angles(math.rad(list[1]), math.rad(list[2]), (math.rad(list[3])))
end

local function sample(rightArm, serverTimeNow)
	local v2 = serverTimeNow % FrenzyPointConfig.Duration
	local frames = FrenzyPointConfig.Frames
	local frame = frames[1]
	local frame2 = frames[#frames]

	for i = 2, #frames do
		frame2 = frames[i]

		if v2 <= frame2.Time then
			break
		else
			frame = frame2
		end
	end

	local v3 = math.clamp((v2 - frame.Time) / math.max(0.001, frame2.Time - frame.Time), 0, 1)
	return rotation(frame[rightArm]):Lerp(rotation(frame2[rightArm]), v3) -- inferred equivalent call
end

local function pose(p, p2, p3)
	local v2

	if p2 then
		v2 = v[p]
	else
		v2 = p
	end

	local v3 = sample(v2, p3)

	if p2 and p == "Right Arm" then
		return CFrame.Angles(math.rad(45 - FrenzyPointConfig.Frames[1].RightUpperArm[1]), 0, 0) * v3
	end

	return v3
end

local function restore(p)
	for k, v2 in p.Controlled do
		if v2.Written and k.Parent and k.Transform == v2.Written then
			k.Transform = v2.Original
		end

		v2.Written = nil
	end
end

local function apply(result)
	if result.Destroyed or result.PublishedReady then
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	for k, v2 in result.Controlled do
		if not (k.Parent and k.Part0 and k.Part1 == v2.Part and v2.Part.Parent) then
			continue
		end

		local name = v2.Part.Name
		local r6 = result.R6
		local v3

		if r6 then
			v3 = v[name]
		else
			v3 = name
		end

		local v4 = sample(v3, serverTimeNow)

		if r6 and name == "Right Arm" then
			v4 = CFrame.Angles(math.rad(45 - FrenzyPointConfig.Frames[1].RightUpperArm[1]), 0, 0) * v4
		end

		if result.R6 then
			local rotation2 = (k.C0 * k.C1:Inverse()).Rotation
			v4 = k.C0.Rotation:Inverse() * rotation2 * v4 * k.C1.Rotation
		end

		v2.Original = k.Transform
		v2.Written = v2.Original:Lerp(v4, result.Weight)
		k.Transform = v2.Written
	end

	if result.Arm and result.Arm.Parent and result.Root.Parent then
		local v2 = result.Root.CFrame * result.Rest
		local v3 = v2.Position + v2.UpVector * result.Arm.Size.Y * 0.5
		local v4 = CFrame.new(v3) * v2.Rotation
		local v5 = sample(v["Right Arm"], serverTimeNow)
		local v6 = v4 * (CFrame.Angles(math.rad(45 - FrenzyPointConfig.Frames[1].RightUpperArm[1]), 0, 0) * v5) * CFrame.new(0, -result.Arm.Size.Y * 0.5, 0)
		result.Arm.CFrame = v2:Lerp(v6, result.Weight)
	end
end

local FrenzyPoint = {}

function FrenzyPoint.create(p)
	local avatar = p.Avatar
	local descendantsByName = {}
	local result = { Controlled = {}, Weight = 0, R6 = true }

	for _, descendant in avatar:GetDescendants() do
		if not ((descendant:IsA("Motor6D") or descendant:IsA("AnimationConstraint")) and descendant.Part1) then
			continue
		end

		descendantsByName[descendant.Part1.Name] = descendant

		if descendant.Part1.Name == "UpperTorso" or descendant.Part1.Name == "RightUpperArm" then
			result.R6 = false
		end
	end

	for k, v2 in descendantsByName do
		if result.R6 then
			k = v[k]
		end

		if k and FrenzyPointConfig.Frames[1][k] then
			result.Controlled[v2] = { Part = v2.Part1 }
		end
	end

	if result.R6 and not descendantsByName["Right Arm"] then
		local rightArm = avatar:FindFirstChild("Right Arm")

		if rightArm and rightArm:IsA("BasePart") and rightArm.Anchored then
			local root = p.Root
			result.Arm = rightArm
			result.Root = root
			result.Rest = p.Root.CFrame:ToObjectSpace(rightArm.CFrame)
		end
	end

	local track

	if not result.R6 then
		track = FrenzyPointTrack.create(p)
	end

	result.Track = track
	result.BeforeAnimation = RunService.PreAnimation:Connect(function()
		restore(result)
		result.PublishedReady = FrenzyPointTrack.step(result.Track, result.Target, result.Weight)
	end)
	result.AfterAnimation = RunService.PreSimulation:Connect(function()
		apply(result)
	end)
	return result
end

function FrenzyPoint:step(target, value)
	if self and not self.Destroyed then
		local weight = math.clamp(value or 0, 0, 1)
		self.Target = target
		self.Weight = weight
	end
end

function FrenzyPoint:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	self.BeforeAnimation:Disconnect()
	self.AfterAnimation:Disconnect()
	restore(self)
	FrenzyPointTrack.destroy(self.Track)

	if self.Arm and self.Arm.Parent and self.Root.Parent then
		self.Arm.CFrame = self.Root.CFrame * self.Rest
	end
end

return FrenzyPoint