local CloneManager = require(script.Parent.CloneManager)
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local CloneScenesClient = {}
local getAnimator = CloneManager.getAnimator

local function serializeEmote(instance)
	local result = {}
	local animator = getAnimator(instance)

	if not animator then
		return result
	end

	for _, v in ipairs(animator:GetPlayingAnimationTracks()) do
		if v.Animation and v.Animation.AnimationId ~= "" then
			table.insert(result, {
				animId = v.Animation.AnimationId,
				looped = v.Looped,
				priority = v.Priority.Value,
				speed = v.Speed,
				timePosition = v.TimePosition,
				weight = v.WeightTarget
			})
		end
	end

	return result
end

local function applyEmote(result, animTracks)
	if type(animTracks) ~= "table" or #animTracks == 0 then
		return
	end

	local animator = getAnimator(result)

	if not animator then
		return
	end

	for _, v in ipairs(animator:GetPlayingAnimationTracks()) do
		v:Stop()
	end

	for _, v in ipairs(animTracks) do
		if not (type(v) == "table" and type(v.animId) == "string" and v.animId ~= "") then
			continue
		end

		local v2 = v
		local success, result2 = pcall(function()
			local animation = Instance.new("Animation")
			animation.AnimationId = v2.animId
			return animation
		end)

		if not (success and result2) then
			continue
		end

		local success2, result3 = pcall(function()
			return animator:LoadAnimation(result2)
		end)

		if not (success2 and result3) then
			continue
		end

		result3.Looped = v.looped == true

		if type(v.priority) == "number" then
			local v3 = v
			pcall(function()
				result3.Priority = Enum.AnimationPriority:FromValue(v3.priority)
			end)
		end

		result3:Play(0, v.weight or 1, v.speed or 1)

		if type(v.timePosition) == "number" then
			result3.TimePosition = v.timePosition
		end
	end
end

function CloneScenesClient.serializeClone(instance)
	local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = instance and instance:FindFirstChild("HumanoidRootPart")

	if not (humanoid and humanoidRootPart) then
		return nil
	end

	local success, result = pcall(function()
		return humanoid:GetAppliedDescription()
	end)

	if not (success and result) then
		return nil
	end

	local displayName

	if not (humanoid.DisplayName == "" or humanoid.DisplayName == humanoid.Name) then
		displayName = humanoid.DisplayName
	end

	return {
		desc = CatalogModule:ToDictionary(result),
		rigType = humanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15",
		cf = { humanoidRootPart.CFrame:GetComponents() },
		displayName = displayName,
		animTracks = serializeEmote(instance)
	}
end

function CloneScenesClient.serializeAll()
	local result = {}

	for _, v in ipairs(CloneManager.getAll()) do
		local serializeClone = CloneScenesClient.serializeClone(v)

		if serializeClone then
			table.insert(result, serializeClone)
		end
	end

	return result
end

function CloneScenesClient.buildFromData(data)
	if type(data) ~= "table" or type(data.desc) ~= "table" then
		return nil
	end

	local success, result = pcall(function()
		return CatalogModule:FromDictionary(data.desc)
	end)

	if not (success and result) then
		return nil
	end

	local r6 = data.rigType == "R6" and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15
	local success2, result2 = pcall(function()
		return game.Players:CreateHumanoidModelFromDescription(result, r6)
	end)

	if not (success2 and result2) then
		return nil
	end

	local v = nil

	if type(data.cf) == "table" and #data.cf >= 12 then
		local success3, result3 = pcall(function()
			return CFrame.new(table.unpack(data.cf))
		end)

		if success3 then
			v = result3
		end
	end

	CloneManager.finalizeClone(result2, v)
	local humanoid = type(data.displayName) == "string"
		and #data.displayName > 0
		and result2:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.DisplayName = data.displayName
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	end

	if type(data.animTracks) == "table" and #data.animTracks > 0 then
		task.delay(0.2, function()
			if result2.Parent then
				applyEmote(result2, data.animTracks)
			end
		end)
	end

	return result2
end

return CloneScenesClient