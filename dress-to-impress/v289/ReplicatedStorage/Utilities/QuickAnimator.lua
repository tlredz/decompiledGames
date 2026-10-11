local QuickAnimator = {}
local RunService = game:GetService("RunService")
local Maid = require(game.ReplicatedStorage.Utilities.Maid)
local v = {}
local v2 = {}

function QuickAnimator:_checkPause()
	if not self._proximityPart then
		return
	end

	local magnitude = (self._proximityPart.CFrame.Position - self._rootPart.Position).Magnitude

	if magnitude < self._pauseDistance and self._paused == true then
		self._paused = false

		for k, v3 in pairs(self._isPlayingCache) do
			k:AdjustSpeed(v3.PlaybackSpeed)
			k:Play(0)
			k.TimePosition = v3.PausedAt
		end
	elseif self._pauseDistance <= magnitude and self._paused == false then
		self._paused = true

		for k, _ in pairs(self._isPlayingCache) do
			k:AdjustSpeed(0)
			self._isPlayingCache[k].PausedAt = k.TimePosition
			k:Stop(0)
		end
	end
end

function QuickAnimator:Play(p, ...)
	if not self._loadedAnimations then
		return
	end

	local loadedAnimation = self._loadedAnimations[p]

	if not loadedAnimation then
		warn("No animation found for", p)
		return
	end

	if not self._paused then
		loadedAnimation:Play(...)
	end

	self._isPlayingCache[loadedAnimation] = { PlaybackSpeed = loadedAnimation.Speed, PausedAt = 0 }
end

function QuickAnimator:PlayAndHold(p, p2)
	if not self._loadedAnimations then
		return
	end

	local loadedAnimation = self._loadedAnimations[p]
	loadedAnimation:Play()
	local timePosition = p2 or loadedAnimation.Length - 1e-6
	loadedAnimation.Stopped:Once(function()
		loadedAnimation:Play(0, 1, 0)
		loadedAnimation.TimePosition = timePosition
	end)
end

function QuickAnimator:IsPlaying(p)
	if not self._loadedAnimations then
		return false
	end

	local loadedAnimation = self._loadedAnimations[p]
	return self._isPlayingCache[loadedAnimation] ~= nil
end

function QuickAnimator:SetPriority(p: string, priority)
	assert(p, "No animation name provided!")
	assert(priority, "No priority provided!")

	if not self._loadedAnimations then
		return
	end

	self._loadedAnimations[p].Priority = priority
end

function QuickAnimator:Stop(p)
	if not self._loadedAnimations then
		return
	end

	local loadedAnimation = self._loadedAnimations[p]
	loadedAnimation:AdjustSpeed(1)
	loadedAnimation:Stop()
	self._isPlayingCache[loadedAnimation] = nil
end

function QuickAnimator:StopAll()
	if not self._loadedAnimations then
		return
	end

	for k, _ in pairs(self._loadedAnimations) do
		self:Stop(k)
	end
end

function QuickAnimator:GetAnimator()
	return self._animator
end

function QuickAnimator:Destroy()
	self._maid:Destroy()
	self._destroyed = true
end

function QuickAnimator:HasTrack(p: string)
	return self._loadedAnimations[p] ~= nil
end

function QuickAnimator:AdjustSpeed(p: string, playbackSpeed: number)
	local loadedAnimation = self._loadedAnimations[p]

	if loadedAnimation then
		loadedAnimation:AdjustSpeed(playbackSpeed)

		if self._isPlayingCache[loadedAnimation] then
			self._isPlayingCache[loadedAnimation].PlaybackSpeed = playbackSpeed
		end
	end
end

function QuickAnimator:GetTrackProperty(p: string, p2: string)
	if self._loadedAnimations[p] then
		return self._loadedAnimations[p][p2]
	end
end

function QuickAnimator:GetTrackTable()
	if self._loadedAnimations then
		return self._loadedAnimations
	end
end

function QuickAnimator:GetTrack(p: string)
	if self._loadedAnimations then
		return self._loadedAnimations[p]
	end
end

function QuickAnimator:SetProximityPart(proximityPart, pauseDistance: number)
	self._proximityPart = proximityPart
	self._pauseDistance = pauseDistance
end

QuickAnimator.__index = QuickAnimator

function QuickAnimator.new(instance, p)
	local object = setmetatable({}, QuickAnimator)
	local humanoid = instance:FindFirstChild("Humanoid") or instance:FindFirstChildOfClass("AnimationController")
	local primaryPart = instance.PrimaryPart
	local animator = humanoid:FindFirstChild("Animator")

	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local magnitude = instance:GetExtentsSize().Magnitude
	object._animator = animator
	object._humanoid = humanoid
	object._rootPart = primaryPart
	object._isPlayingCache = {}
	object._proximityPart = nil
	object._paused = false
	object._pauseDistance = magnitude * 2.1
	object._destroyed = false
	object._maid = Maid.new()

	local function populate(tracks)
		for k, item in pairs(tracks) do
			local v3 = v[item]

			if not v3 then
				v3 = Instance.new("Animation")
				v3.AnimationId = "rbxassetid://" .. tostring(item)
				v[item] = v3
			end

			local track = object._animator:LoadAnimation(v3)
			object._maid:GiveTask(function()
				track:Stop(0)
				track:Destroy()
			end)
			tracks[k] = track
		end

		return tracks
	end

	local success, result = pcall(function()
		object._loadedAnimations = populate(table.clone(p))
	end)

	if not success then
		warn("FAILED TO LOAD ANIMATIONS", result)
	end

	if RunService:IsClient() then
		object:SetProximityPart(workspace.CurrentCamera, 100)
	end

	table.insert(v2, object)
	return object
end

return QuickAnimator