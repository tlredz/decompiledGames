local CloneConfig = script.Parent.CloneConfig
local SyncPose = require(game.ReplicatedStorage.Modules.Pose.SyncPose)
local CopyAccessoryModifications = require(game.ReplicatedStorage.Modules.Util.CopyAccessoryModifications)
local CloneManager = {
	CLONE_TAG = script:GetFullName(),
	getAnimator = function(instance)
		local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")
		return humanoid and humanoid:FindFirstChildOfClass("Animator")
	end
}
local getAnimator = CloneManager.getAnimator

function CloneManager.getAll()
	local CollectionService = game:GetService("CollectionService")
	return CollectionService:GetTagged(CloneManager.CLONE_TAG)
end

function CloneManager.isPosed(instance)
	return instance ~= nil and instance:GetAttribute("PoseApplied") == true
end

function CloneManager.anyPosed()
	for _, v in ipairs(CloneManager.getAll()) do
		if CloneManager.isPosed(v) then
			return true
		end
	end

	return false
end

function CloneManager.wireHover(parent)
	local clickDetector = parent and parent:FindFirstChildOfClass("ClickDetector")

	if not clickDetector then
		return
	end

	clickDetector.MouseHoverEnter:Connect(function()
		if parent:FindFirstChild("HoverHighlight") then
			return
		end

		local highlight = Instance.new("Highlight")
		highlight.Name = "HoverHighlight"
		highlight.FillColor = CloneConfig:GetAttribute("PREVIEW_FILL")
		highlight.FillTransparency = CloneConfig:GetAttribute("PREVIEW_FILL_TRANSPARENCY")
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = parent
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		local hoverHighlight = parent:FindFirstChild("HoverHighlight")

		if hoverHighlight then
			hoverHighlight:Destroy()
		end
	end)
end

function CloneManager.sync(list)
	local character = game.Players.LocalPlayer.Character
	local poseApplied = character and character:GetAttribute("PoseApplied")
	local animator = getAnimator(character)

	for _, v in ipairs(list) do
		if not (v and v.Parent) then
			continue
		end

		local animator2 = getAnimator(v)

		if animator2 then
			for _, v2 in ipairs(animator2:GetPlayingAnimationTracks()) do
				v2:Stop()
			end
		end

		if poseApplied then
			SyncPose.Start(v, nil, false)
		elseif animator and animator2 then
			SyncPose.Stop(v)

			for _, v2 in ipairs(animator:GetPlayingAnimationTracks()) do
				local track = animator2:LoadAnimation(v2.Animation)
				track.Looped = v2.Looped
				track.Priority = v2.Priority
				track:Play(0, v2.WeightTarget, v2.Speed)
				track.TimePosition = v2.TimePosition
			end
		end
	end
end

function CloneManager:finalizeClone(cframe: CFrame?)
	local humanoid = self:WaitForChild("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	for _, descendant in ipairs(self:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") or descendant:IsA("Light") or descendant:IsA("BillboardGui") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.CollisionGroup = "Players"
		end
	end

	if cframe then
		local humanoidRootPart = self:FindFirstChild("HumanoidRootPart")

		if humanoidRootPart then
			humanoidRootPart.CFrame = cframe
		else
			self:PivotTo(cframe)
		end
	end

	self:AddTag(CloneManager.CLONE_TAG)
	self.Name = "PlayerClone"
	self.Parent = workspace
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 128
	clickDetector.Parent = self
end

local finalizeClone = CloneManager.finalizeClone

function CloneManager.build(p)
	local character = game.Players.LocalPlayer.Character

	if not character then
		return nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return nil
	end

	local success, result = pcall(function()
		return humanoid:GetAppliedDescription()
	end)

	if not (success and result) then
		return nil
	end

	local rigType = humanoid.RigType
	local success2, result2 = pcall(function()
		return game.Players:CreateHumanoidModelFromDescription(result, rigType)
	end)

	if not (success2 and result2) then
		return nil
	end

	finalizeClone(result2, p)
	CopyAccessoryModifications:Apply(result2)
	task.delay(0.2, function()
		if not result2.Parent then
			return
		end

		CloneManager.sync({ result2 })
	end)
	return result2
end

function CloneManager.update(folder)
	local character = game.Players.LocalPlayer.Character

	if not (folder and folder.Parent and character) then
		return false
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local humanoid2 = folder:FindFirstChildOfClass("Humanoid")

	if not (humanoid and humanoid2) then
		return false
	end

	humanoid2:ApplyDescription(humanoid:GetAppliedDescription())
	CopyAccessoryModifications:Apply(folder)

	for _, part in ipairs(folder:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Players"
		end
	end

	return true
end

return CloneManager