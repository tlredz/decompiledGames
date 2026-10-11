local createVector = vector.create
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local LiveAdminConfig = require(Shared.LiveAdminConfig)
local LiveAdminRules = require(Shared.LiveAdminRules)
local Avatar = require(script.Parent.Avatar)
local Effects = require(script.Parent.Effects)
local Idle = require(script.Parent.Idle)
local Swing = require(script.Parent.Swing)
local Shovel = require(script.Parent.Shovel)
local ShovelDig = require(script.Parent.ShovelDig)
local SmashConfig = require(script.Parent.Parent.AbuseEvents.SmashConfig)
local Giant = {}

local function ease(p) -- 2 equivalent calls inferred from this helper
	return p * p * (3 - 2 * p)
end

local function rumble() -- 2 equivalent calls inferred from this helper
	return Effects.playSound(
		LiveAdminConfig.RumbleSoundId,
		LiveAdminConfig.RumbleSoundVolume,
		LiveAdminConfig.RumbleSoundPlaybackSpeed
	)
end

local function settle(state, p)
	if (state.HoverHeight or 0) > 0.01 then
		return
	end

	local rootToFeetOffset = Avatar.getRootToFeetOffset(state.AvatarRecord)

	if rootToFeetOffset then
		local v = rootToFeetOffset - state.AvatarRecord.RootToGroundOffset
		state.Settle += (v - state.Settle) * (1 - math.exp(-10 * p))
	end
end

local function pivot(state, depth)
	state.Depth = depth
	state.AppliedHoverHeight = state.HoverHeight or 0
	state.AvatarRecord.Avatar:PivotTo(CFrame.new(state.StandPosition + Vector3.new(
		0,
		(state.HoverHeight or 0) + state.Settle - depth,
		0
	)) * CFrame.Angles(0, state.Yaw, 0))
	local avatarRecord = state.AvatarRecord
	local nameplate = avatarRecord.Nameplate
	nameplate.Enabled = state.Visible ~= false
		and avatarRecord.Head.Position.Y + avatarRecord.Head.Size.Y * 0.5 > state.GroundY
end

function Giant:setVisible(visible)
	if not self or self.Destroyed then
		return
	end

	self.Visible = visible
	local avatarRecord = self.AvatarRecord

	if visible then
		avatarRecord.Avatar.Parent = self.Parent
		Avatar.reveal(avatarRecord)
		pivot(self, self.Depth)
	else
		if not self.Parked then
			self.Parked = Instance.new("Folder")
			self.Parked.Name = "ParkedLiveAdminRig"
		end

		avatarRecord.Nameplate.Enabled = false
		avatarRecord.Avatar.Parent = self.Parked
	end
end

function Giant.create(parent, data, p)
	local groundPosition = data.groundPosition
	local create = Avatar.create
	local v = {
		UserId = data.adminUserId,
		DisplayName = data.adminDisplayName,
		ShowVerifiedBadge = data.hasVerifiedBadge == true
	}
	local avatarRecord = create(parent, groundPosition, createVector(0, 0, -1), v)

	if not avatarRecord then
		return nil
	end

	local v2 = {
		Parent = parent,
		Visible = not (p and p.Hidden),
		AvatarRecord = avatarRecord,
		GroundY = groundPosition.Y,
		StandPosition = groundPosition + Vector3.new(0, avatarRecord.RootToGroundOffset, 0),
		Yaw = 0,
		Depth = avatarRecord.EmergeDepth,
		HoverHeight = 0,
		Settle = 0,
		SwingSequence = 0,
		Swing = Swing.load(avatarRecord)
	}
	local v3 = data.startTime + LiveAdminConfig.EmergeDelaySeconds + LiveAdminConfig.EmergeSeconds

	if workspace:GetServerTimeNow() < v3 then
		v2.Rumble = rumble() -- inferred equivalent call
	end

	local function step(value)
		if v2.Destroyed or v2.Sinking then
			return
		end

		local v4 = v2
		local v5 = value or 0
		local v6 = not ((v4.HoverHeight or 0) > 0.01) and Avatar.getRootToFeetOffset(v4.AvatarRecord)

		if v6 then
			local v7 = v6 - v4.AvatarRecord.RootToGroundOffset
			v4.Settle += (v7 - v4.Settle) * (1 - math.exp(-10 * v5))
		end

		local serverTimeNow = workspace:GetServerTimeNow()
		local emergeAlpha = LiveAdminRules.emergeAlpha(
			data.startTime,
			serverTimeNow,
			LiveAdminConfig.EmergeDelaySeconds,
			LiveAdminConfig.EmergeSeconds
		)

		if not v2.TurnPaused then
			v2.Yaw += math.rad(LiveAdminConfig.IdleTurnDegreesPerSecond) * math.max(0, serverTimeNow - math.max(v2.LastStep or v3, v3))
		end

		v2.LastStep = serverTimeNow

		if v2.Visible then
			Avatar.reveal(avatarRecord)
		end

		pivot(v2, avatarRecord.EmergeDepth * (1 - ease(emergeAlpha))) -- inferred equivalent call

		if emergeAlpha >= 1 and not v2.IdleStarted then
			v2.IdleStarted = true
			v2.Idle = Idle.play(avatarRecord)
		end

		Idle.setMuted(v2.Idle, (v2.HoverHeight or 0) > 0.01)

		if emergeAlpha >= 1 and v2.Rumble then
			Effects.fadeOutSound(v2.Rumble, LiveAdminConfig.RumbleFadeSeconds)
			v2.Rumble = nil
			Effects.playSound(
				LiveAdminConfig.StompSoundId,
				LiveAdminConfig.StompSoundVolume,
				LiveAdminConfig.StompSoundPlaybackSpeed
			)
			Effects.shake(2.2, LiveAdminConfig.SurfaceShakeSeconds)
		end
	end

	step()

	if not v2.Visible then
		Giant.setVisible(v2, false)
	end

	v2.Connection = RunService.RenderStepped:Connect(step)
	return v2
end

function Giant.getStandPosition(p)
	return p.StandPosition
end

function Giant.getHead(p)
	return p and p.AvatarRecord.Head
end

function Giant.getHammerHandle(p)
	return p and p.AvatarRecord.HammerHandle
end

function Giant:facePosition(p)
	if not self or self.Destroyed or self.Sinking or typeof(p) ~= "Vector3" then
		return false
	end

	local v = p - self.StandPosition

	if Vector3.new(v.X, 0, v.Z).Magnitude < 0.01 then
		return false
	end

	self.Yaw = math.atan2(-v.X, -v.Z)
	self.TurnPaused = true
	pivot(self, self.Depth)
	return true
end

function Giant:restHammer()
	if not self or self.Destroyed then
		return
	end

	self.SwingSequence += 1
	ShovelDig.destroy(self.ShovelDig)
	Shovel.destroy(self.Shovel)
	self.ShovelDig = nil
	self.Shovel = nil
	Swing.rest(self.Swing)
	Idle.setWeight(self.Idle, 1, SmashConfig.SwingRecoverySeconds)
	self.TurnPaused = false
end

function Giant:digShovel(p, p2)
	if not self or self.Destroyed or self.Sinking or not self.AvatarRecord.Avatar.Parent then
		return nil
	end

	Giant.restHammer(self)
	local shovel = Shovel.create(self.AvatarRecord)

	if not shovel then
		return nil
	end

	self.Shovel = shovel
	self.TurnPaused = true
	Idle.setWeight(self.Idle, 0, 0.12)
	self.ShovelDig = ShovelDig.play(self.AvatarRecord, p, p2)
	return shovel
end

function Giant.restShovel(p, p2)
	if p and p2 and p.Shovel == p2 then
		Giant.restHammer(p)
	end
end

function Giant:holdHammerRaised()
	if self and not (self.Destroyed or self.Sinking) then
		self.TurnPaused = true
		Idle.setWeight(self.Idle, 0, 0.1)
		return Swing.hold(self.Swing)
	else
		return false
	end
end

function Giant:swingHammer(options)
	if not self or self.Destroyed or self.Sinking then
		return false
	end

	local v = options or {}
	self.TurnPaused = true
	self.SwingSequence += 1
	local swingSequence = self.SwingSequence
	Idle.setWeight(self.Idle, 0, 0.08)
	Swing.play(self.Swing, v.Elapsed)
	Effects.playSound(SmashConfig.SwingSoundId, SmashConfig.SwingSoundVolume, SmashConfig.SwingSoundPlaybackSpeed)
	local v2 = SmashConfig.MiningSwingImpactSeconds + (v.HoldAfterImpact and 0 or SmashConfig.ImpactRestSeconds)
	task.delay(math.max(0, v2 - (v.Elapsed or 0)), function()
		if self.Destroyed or self.Sinking or self.SwingSequence ~= swingSequence then
			return
		end

		if v.HoldAfterImpact then
			Giant.holdHammerRaised(self)
		else
			Giant.restHammer(self)
		end
	end)
	return true
end

function Giant:destroy()
	if not self or self.Destroyed then
		return
	end

	if self.HoverCleanup then
		self.HoverCleanup()
	end

	self.Destroyed = true

	if self.Connection then
		self.Connection:Disconnect()
	end

	if self.Rumble then
		Effects.fadeOutSound(self.Rumble, LiveAdminConfig.RumbleFadeSeconds)
	end

	Idle.destroy(self.Idle)
	Swing.destroy(self.Swing)
	ShovelDig.destroy(self.ShovelDig)
	Shovel.destroy(self.Shovel)
	self.AvatarRecord.Avatar:Destroy()

	if self.Parked then
		self.Parked:Destroy()
	end
end

function Giant:sink()
	if not self or self.Destroyed or self.Sinking then
		return
	end

	local v = self.Depth - (self.AppliedHoverHeight or self.HoverHeight or 0)
	self.Sinking = true

	if self.HoverCleanup then
		self.HoverCleanup()
	end

	Giant.restHammer(self)

	if self.Connection then
		self.Connection:Disconnect()
	end

	if self.Rumble then
		Effects.fadeOutSound(self.Rumble, LiveAdminConfig.RumbleFadeSeconds)
	end

	self.Rumble = rumble() -- inferred equivalent call
	local lastTime = os.clock()
	self.Connection = RunService.RenderStepped:Connect(function()
		local v2 = math.clamp((os.clock() - lastTime) / LiveAdminConfig.SinkSeconds, 0, 1)
		pivot(self, v + (self.AvatarRecord.EmergeDepth - v) * ease(v2)) -- inferred equivalent call

		if v2 >= 1 then
			Giant.destroy(self)
		end
	end)
end

return Giant