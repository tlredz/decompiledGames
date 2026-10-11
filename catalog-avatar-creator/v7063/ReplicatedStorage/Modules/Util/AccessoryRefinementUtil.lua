local createVector = vector.create
local AccessoryRefinementUtil = {}
local AvatarEditorService = game:GetService("AvatarEditorService")
local success, result = pcall(function()
	return AvatarEditorService:GetAvatarRules()
end)
local Configs = require(game.ReplicatedStorage.Configs)
local RunService = game:GetService("RunService")
local isStudio = RunService:IsStudio()

if not isStudio then
	local RunService2 = game:GetService("RunService")

	if RunService2:IsServer() and game.PrivateServerOwnerId ~= 0 then
		isStudio = true
	else
		local RunService3 = game:GetService("RunService")
		isStudio = RunService3:IsClient() and game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer()
	end
end

function AccessoryRefinementUtil.GetAccessoryDescription(_, instance, p: number)
	for _, accessoryDescription in pairs(instance:GetChildren()) do
		if accessoryDescription:IsA("AccessoryDescription") and accessoryDescription.AssetId == p then
			return accessoryDescription
		end
	end
end

function AccessoryRefinementUtil.GetAppliedInstanceFromCharacterModel(_, instance, p: number)
	local humanoid = instance:FindFirstChild("Humanoid")
	local humanoidDescription = humanoid and humanoid:FindFirstChildOfClass("HumanoidDescription")

	if humanoidDescription then
		for _, accessoryDescription in pairs(humanoidDescription:GetChildren()) do
			if not (accessoryDescription:IsA("AccessoryDescription") and accessoryDescription.AssetId == p) then
				continue
			end

			local v = accessoryDescription
			local success2, result2 = pcall(function()
				return v:GetAppliedInstance()
			end)

			if success2 then
				return result2
			end
		end
	end
end

function AccessoryRefinementUtil.IsAccessoryDescriptionWithinBounds(_, data, p)
	print("IsAccessoryDescriptionWithinBounds:", data, p)
	local v = p
		or isStudio and Configs.AccessoryRefinement_PrivateServer_BoundsMultiplier
		or Configs.AccessoryRefinement_CanBoundsBeExpandedInPublicServers
		and Configs.AccessoryRefinement_PublicServer_BoundsMultiplier
		or Configs.AccessoryRefinement_Default_BoundsMultiplier

	if not success then
		return true
	end

	local v2 = result.AccessoryRefinementLowerBounds[data.AccessoryType.Name]
		or result.AccessoryRefinementLowerBounds[data.AccessoryType.Name .. "Accessory"]
		or result.AccessoryRefinementLowerBounds.Hat
	local v3 = result.AccessoryRefinementUpperBounds[data.AccessoryType.Name]
		or result.AccessoryRefinementUpperBounds[data.AccessoryType.Name .. "Accessory"]
		or result.AccessoryRefinementUpperBounds.Hat

	if
		data.Scale.X > v3.Scale.XScale * v.Scale
		or data.Scale.Y > v3.Scale.YScale * v.Scale
		or data.Scale.Z > v3.Scale.ZScale * v.Scale
	then
		return false
	end

	if
		data.Scale.X < v2.Scale.XScale / v.Scale
		or data.Scale.Y < v2.Scale.YScale / v.Scale
		or data.Scale.Z < v2.Scale.ZScale / v.Scale
	then
		return false
	end

	if
		data.Position.X > v3.Position.XPosition * v.Position
		or data.Position.Y > v3.Position.YPosition * v.Position
		or data.Position.Z > v3.Position.ZPosition * v.Position
	then
		return false
	end

	if
		data.Position.X < v2.Position.XPosition * v.Position
		or data.Position.Y < v2.Position.YPosition * v.Position
		or data.Position.Z < v2.Position.ZPosition * v.Position
	then
		return false
	end

	if
		data.Rotation.X > v3.Rotation.XRotation * v.Rotation
		or data.Rotation.Y > v3.Rotation.YRotation * v.Rotation
		or data.Rotation.Z > v3.Rotation.ZRotation * v.Rotation
	then
		return false
	end

	return not (data.Rotation.X < v2.Rotation.XRotation * v.Rotation or data.Rotation.Y < v2.Rotation.YRotation * v.Rotation or data.Rotation.Z < v2.Rotation.ZRotation * v.Rotation)
end

function AccessoryRefinementUtil.ClampAccessoryDescriptionWithinBounds(_, state, p)
	if not success then
		return true
	end

	local v = p
		or isStudio and Configs.AccessoryRefinement_PrivateServer_BoundsMultiplier
		or Configs.AccessoryRefinement_CanBoundsBeExpandedInPublicServers
		and Configs.AccessoryRefinement_PublicServer_BoundsMultiplier
		or Configs.AccessoryRefinement_Default_BoundsMultiplier
	local v2 = result.AccessoryRefinementLowerBounds[state.AccessoryType.Name]
		or result.AccessoryRefinementLowerBounds[state.AccessoryType.Name .. "Accessory"]
		or result.AccessoryRefinementLowerBounds.Hat
	local v3 = result.AccessoryRefinementUpperBounds[state.AccessoryType.Name]
		or result.AccessoryRefinementUpperBounds[state.AccessoryType.Name .. "Accessory"]
		or result.AccessoryRefinementUpperBounds.Hat

	if v3 and v2 then
		state.Position = Vector3.new(
			math.clamp(state.Position.X, v2.Position.XPosition * v.Position, v3.Position.XPosition * v.Position),
			math.clamp(state.Position.Y, v2.Position.YPosition * v.Position, v3.Position.YPosition * v.Position),
			(math.clamp(state.Position.Z, v2.Position.ZPosition * v.Position, v3.Position.ZPosition * v.Position))
		)
		state.Rotation = Vector3.new(
			math.clamp(state.Rotation.X, v2.Rotation.XRotation * v.Rotation, v3.Rotation.XRotation * v.Rotation),
			math.clamp(state.Rotation.Y, v2.Rotation.YRotation * v.Rotation, v3.Rotation.YRotation * v.Rotation),
			(math.clamp(state.Rotation.Z, v2.Rotation.ZRotation * v.Rotation, v3.Rotation.ZRotation * v.Rotation))
		)
		state.Scale = Vector3.new(
			math.clamp(state.Scale.X, v2.Scale.XScale / v.Scale, v3.Scale.XScale * v.Scale),
			math.clamp(state.Scale.Y, v2.Scale.YScale / v.Scale, v3.Scale.YScale * v.Scale),
			(math.clamp(state.Scale.Z, v2.Scale.ZScale / v.Scale, v3.Scale.ZScale * v.Scale))
		)
	else
		state.Position = createVector(0, 0, 0)
		state.Rotation = createVector(0, 0, 0)
		state.Scale = createVector(1, 1, 1)
	end
end

function AccessoryRefinementUtil.RemoveTransformationsFromHumanoidDescription(_, object)
	local accessories = object:GetAccessories(true)

	for _, accessory in pairs(accessories) do
		if accessory.Position then
			accessory.Position = createVector(0, 0, 0)
		end

		if accessory.Rotation then
			accessory.Rotation = createVector(0, 0, 0)
		end

		if accessory.Scale then
			accessory.Scale = createVector(1, 1, 1)
		end
	end

	object:SetAccessories(accessories, true)
end

return AccessoryRefinementUtil