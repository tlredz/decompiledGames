local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiveAdminIdleConfig = require(ReplicatedStorage.Shared.LiveAdminIdleConfig)
local v = {
	Torso = "UpperTorso",
	["Right Arm"] = "RightUpperArm",
	["Left Arm"] = "LeftUpperArm",
	Head = "Head"
}

local function ease(p) -- 2 equivalent calls inferred from this helper
	return p * p * (3 - 2 * p)
end

local function wave(p, p2, value)
	return (math.sin(6.283185307179586 * (p / p2 + (value or 0))))
end

local function heft(p)
	local v2 = p % LiveAdminIdleConfig.HeftEverySeconds / LiveAdminIdleConfig.HeftSeconds

	if v2 >= 1 then
		return 0
	end

	if v2 < 0.45 then
		return ease(v2 / 0.45) -- inferred equivalent call
	end

	if v2 < 0.6 then
		return 1
	end

	local v3 = (v2 - 0.6) / 0.4
	return 1 - ease(math.min(v3 / 0.4, 1)) - math.sin(v3 * 3.141592653589793 * 3) * 0.2 * (1 - v3) -- inferred equivalent call
end

local function sample(serverTimeNow, r6)
	local v2 = math.sin(6.283185307179586 * (serverTimeNow / LiveAdminIdleConfig.BreathSeconds + 0)) * LiveAdminIdleConfig.BreathDegrees
	local v3 = math.sin(6.283185307179586 * (serverTimeNow / LiveAdminIdleConfig.BreathSeconds + -0.12)) * LiveAdminIdleConfig.BreathDegrees
	local v4 = math.sin(6.283185307179586 * (serverTimeNow / LiveAdminIdleConfig.SwaySeconds + 0)) * LiveAdminIdleConfig.SwayDegrees
	local v5 = 0.7 * math.sin(6.283185307179586 * (serverTimeNow / LiveAdminIdleConfig.ScanSeconds + 0)) + 0.3 * math.sin(6.283185307179586 * (serverTimeNow / (LiveAdminIdleConfig.ScanSeconds * 0.43) + 0))
	local v6 = heft(serverTimeNow)
	return {
		LowerTorso = { 0, 0, v4 },
		RightUpperLeg = { 0, 0, -v4 },
		LeftUpperLeg = { 0, 0, -v4 },
		UpperTorso = { -2 + v2 - 2 * v6, v5 * LiveAdminIdleConfig.ScanTorsoDegrees, -0.8 * v4 },
		Head = {
			-LiveAdminIdleConfig.LookDownDegrees + v3 - 0.5 * LiveAdminIdleConfig.HeftGlanceDegrees * v6,
			v5 * LiveAdminIdleConfig.ScanHeadDegrees * (1 - v6) - LiveAdminIdleConfig.HeftGlanceDegrees * v6,
			1.5 * v4
		},
		LeftUpperArm = { 2 * v4, 0, -4 - v3 },
		LeftLowerArm = { 8 + 2 * v2, 0, 0 },
		RightUpperArm = {
			LiveAdminIdleConfig.RestShoulderDegrees + (not r6 and 0 or LiveAdminIdleConfig.RestElbowDegrees) + LiveAdminIdleConfig.HeftShoulderDegrees * v6,
			0,
			3 + v3
		},
		RightLowerArm = { LiveAdminIdleConfig.RestElbowDegrees + LiveAdminIdleConfig.HeftElbowDegrees * v6, 0, 0 }
	}
end

local function restore(p)
	for k, v2 in p.Controlled do
		if v2.Written and k.Parent and k.Transform == v2.Written then
			k.Transform = v2.Original
		end

		v2.Written = nil
	end
end

local function apply(state, dt)
	if state.Destroyed then
		return
	end

	local v2 = state.Muted and 0 or 1
	local v3 = dt / math.max(0.01, LiveAdminIdleConfig.FadeSeconds)
	state.Fade = math.clamp(state.Fade + math.clamp(v2 - state.Fade, -v3, v3), 0, 1)
	local v4 = state.Fade * state.GetIdleWeight()

	if v4 <= 0.001 then
		return
	end

	local v5 = sample(workspace:GetServerTimeNow(), state.R6)

	for k, v6 in state.Controlled do
		local v7 = v5[v6.Key]

		if not (v7 and k.Parent and k.Part0 and k.Part1 == v6.Part) then
			continue
		end

		if not v6.Part.Parent then
			continue
		end

		local cframe = CFrame.Angles(math.rad(v7[1]), math.rad(v7[2]), (math.rad(v7[3])))
		local rotation = k.C1.Rotation
		v6.Original = k.Transform
		v6.Written = v6.Original * rotation:Inverse() * CFrame.identity:Lerp(cframe, v4) * rotation
		k.Transform = v6.Written
	end
end

local IdlePose = {}

function IdlePose.create(p, getIdleWeight)
	local motor6DsByName = {}
	local flag = true
	local v2 = { Controlled = {}, Fade = 0, Muted = false, GetIdleWeight = getIdleWeight }

	for _, motor6D in p.Avatar:GetDescendants() do
		if not (motor6D:IsA("Motor6D") and motor6D.Part1) then
			continue
		end

		motor6DsByName[motor6D.Part1.Name] = motor6D

		if motor6D.Part1.Name == "UpperTorso" or motor6D.Part1.Name == "RightUpperArm" then
			flag = false
		end
	end

	for k, v3 in motor6DsByName do
		if flag then
			k = v[k]
		end

		if k then
			v2.Controlled[v3] = { Part = v3.Part1, Key = k }
		end
	end

	v2.R6 = flag
	v2.BeforeAnimation = RunService.PreAnimation:Connect(function()
		restore(v2)
	end)
	v2.AfterAnimation = RunService.PreSimulation:Connect(function(dt)
		apply(v2, dt)
	end)
	return v2
end

function IdlePose:setMuted(p)
	if self and not self.Destroyed then
		self.Muted = p == true
	end
end

function IdlePose:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true
	self.BeforeAnimation:Disconnect()
	self.AfterAnimation:Disconnect()
	restore(self)
end

return IdlePose