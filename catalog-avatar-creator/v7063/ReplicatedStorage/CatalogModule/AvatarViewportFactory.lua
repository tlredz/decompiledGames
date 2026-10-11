local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Assets = game.ReplicatedStorage:WaitForChild("Assets")
local parentModule = require(script.Parent)
local ItemDetailsFetcher = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher)
local AvatarViewportFactory = {
	CreateDraggableVPFNPC = function(_, p, p2, p3)
		if
			p == nil
			and RunService:IsClient()
			and not game.Players.LocalPlayer.Character.Humanoid:FindFirstChild("HumanoidDescription")
		then
			return
		end

		local clone = Assets.UIs.DraggableNPCVPF:Clone()
		local v = p3
			or game.Players:CreateHumanoidModelFromDescription(
				p or RunService:IsClient() and game.Players.LocalPlayer.Character.Humanoid:GetAppliedDescription(),
				p2 or RunService:IsClient() and game.Players.LocalPlayer.Character.Humanoid.RigType or Enum.HumanoidRigType.R15,
				Enum.AssetTypeVerification.Always
			)
		local worldModel = Instance.new("WorldModel")
		worldModel.Name = "WorldModel"
		worldModel.Parent = clone
		local v2 = nil

		for _, luaSourceContainer in pairs(v:GetChildren()) do
			if not luaSourceContainer:IsA("LuaSourceContainer") then
				continue
			end

			luaSourceContainer.Disabled = true

			if luaSourceContainer.Name == "Animate" then
				v2 = luaSourceContainer
			end
		end

		v.Name = "NPC"
		v.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		v.PrimaryPart = v.HumanoidRootPart

		if p3 then
			v:PivotTo(CFrame.new())
		end

		v.Parent = worldModel
		clone.Target.Value = v.HumanoidRootPart

		if RunService:IsClient() and game.ReplicatedStorage.Events.ClientGetSetting:Invoke("ClassicAvatarScene") then
			local ancestryChangedConnection = nil
			ancestryChangedConnection = clone.AncestryChanged:Connect(function()
				if
					clone.Parent
					and clone.Parent.Name == "ViewportHolder"
					and clone.Parent.Parent
					and clone.Parent.Parent.Name == "AvatarPreview"
					and clone.Parent.Parent:FindFirstChild("Perspective")
				then
					ancestryChangedConnection:Disconnect()
					ancestryChangedConnection = nil
					local clone2 = game.ReplicatedStorage.Assets.Models.AvatarEditorScene:Clone()
					clone2:SetPrimaryPartCFrame(v:GetPrimaryPartCFrame())
					clone2.Parent = clone
				end
			end)
		end

		clone.AncestryChanged:Connect(function()
			if clone.Parent and clone.Parent:IsA("GuiObject") then
				clone.BackgroundColor3 = clone.Parent.BackgroundColor3
			elseif clone.Parent and clone.Parent.Parent and clone.Parent.Parent:IsA("GuiObject") then
				clone.BackgroundColor3 = clone.Parent.Parent.BackgroundColor3
			end
		end)
		local ancestryChangedConnection = nil
		ancestryChangedConnection = clone.AncestryChanged:Connect(function()
			if clone:IsDescendantOf(game.Players.LocalPlayer.PlayerGui) then
				ancestryChangedConnection:Disconnect()
				ancestryChangedConnection = nil
				task.wait(0.05)

				if #v:WaitForChild("Humanoid"):GetPlayingAnimationTracks() <= 0 then
					local animate = v:WaitForChild("Animate")
					animate.Disabled = true

					local function PlayIdleAnim(animation1)
						for _, v3 in pairs(v.Humanoid:GetPlayingAnimationTracks()) do
							if v3.Name == "OutfitIdleAnim" then
								v3:Stop()
							end
						end

						local track = v.Humanoid:LoadAnimation(animation1)
						track.Looped = true
						track.Priority = Enum.AnimationPriority.Core
						track.Name = "OutfitIdleAnim"
						track:Play()
					end

					if animate:FindFirstChild("idle") then
						PlayIdleAnim(animate.idle:FindFirstChild("Animation1") or animate.idle:FindFirstChildOfClass("Animation"))
					end

					animate.ChildAdded:Connect(function(child)
						if child.Name == "idle" then
							PlayIdleAnim(child:FindFirstChild("Animation1") or child:FindFirstChildOfClass("Animation"))
						end
					end)
				end
			end
		end)
		clone.AncestryChanged:Connect(function()
			if v2 and clone:IsDescendantOf(game.Players.LocalPlayer.PlayerGui) then
				v2.Enabled = false
				task.wait(0.05)
				v2.Enabled = true
			end
		end)
		local humanoid = v.Humanoid
		humanoid.ApplyDescriptionFinished:Connect(function(_)
			for _, v3 in pairs(v:QueryDescendants("WrapLayer")) do
				v3.Enabled = false
				task.wait()
				v3.Enabled = true
			end
		end)
		humanoid.ApplyDescriptionFinished:Connect(function()
			local animate = v:WaitForChild("Animate")
			animate.Enabled = false
			task.wait()
			animate.Enabled = true
		end)
		return clone
	end
}

local function round(y, p) -- 1 equivalent call inferred from this helper
	return math.floor(y / p + 0.5) * p
end

function AvatarViewportFactory.CreateAvatarReference(_, p, p2)
	local clone = Assets.UIs.DraggableNPCVPF:Clone()
	local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
		p,
		p2 or Enum.HumanoidRigType.R15,
		Enum.AssetTypeVerification.Always
	)
	local worldModel = Instance.new("WorldModel")
	worldModel.Name = "WorldModel"
	worldModel.Parent = clone

	for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
		if luaSourceContainer:IsA("LuaSourceContainer") then
			luaSourceContainer.Disabled = true
		end
	end

	humanoidModelFromDescription.Name = "NPC"
	humanoidModelFromDescription.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoidModelFromDescription.PrimaryPart = humanoidModelFromDescription.HumanoidRootPart
	humanoidModelFromDescription.Parent = worldModel
	clone.Target.Value = humanoidModelFromDescription.HumanoidRootPart
	clone.AncestryChanged:Connect(function()
		if clone.Parent and clone.Parent:IsA("GuiObject") then
			clone.BackgroundColor3 = clone.Parent.BackgroundColor3
		elseif clone.Parent and clone.Parent.Parent and clone.Parent.Parent:IsA("GuiObject") then
			clone.BackgroundColor3 = clone.Parent.Parent.BackgroundColor3
		end
	end)
	local batchItemDetails = ItemDetailsFetcher:GetBatchItemDetails(
			parentModule:GetEquippedAssetIds(p),
			Enum.AvatarItemType.Asset
		)
		or {}
	local humanoidDescription = humanoidModelFromDescription:WaitForChild("Humanoid"):WaitForChild("HumanoidDescription")
	local v = {}

	for _, accessoryDescription in pairs(humanoidDescription:GetChildren()) do
		if not accessoryDescription:IsA("AccessoryDescription") then
			continue
		end

		local v2 = v[accessoryDescription.AccessoryType]
		v[accessoryDescription.AccessoryType] = true
		local v3 = accessoryDescription
		local success, result = pcall(function()
			local appliedInstance = v3:GetAppliedInstance()

			if appliedInstance then
				appliedInstance:SetAttribute("AssetId", v3.AssetId)
				appliedInstance:SetAttribute("IsLayered", v3.IsLayered)
			end
		end)

		if success then
			continue
		end

		warn(result)
		v[accessoryDescription.AccessoryType] = v2
	end

	local v2 = UserInputService.TouchEnabled and 2 or 3
	Assets.UIs.AvatarReference.AvatarReferenceLine.Size = UDim2.fromOffset(v2, 0)
	Assets.UIs.AvatarReference.AvatarReferenceAssetInfoFrame.LineLeft.Size = UDim2.new(0, v2 + 1, 1, 0)
	Assets.UIs.AvatarReference.AvatarReferenceAssetInfoFrame.LineRight.Size = UDim2.new(0, v2 + 1, 1, 0)
	Assets.UIs.AvatarReference.AvatarReferenceAccessoryPositionMarker.Size = UDim2.fromOffset(v2 * 3, v2 * 3)
	local v3 = {}

	local function CreateAssetMarker(p3, p4: number)
		if not (p3 and p4) then
			return
		end

		local clone2 = Assets.UIs.AvatarReference.AvatarReferenceAccessoryPositionMarker:Clone()
		local clone3 = Assets.UIs.AvatarReference.AvatarReferenceAccessoryPositionMarker:Clone()
		local clone4 = Assets.UIs.AvatarReference.AvatarReferenceLine:Clone()
		local clone5 = Assets.UIs.AvatarReference.AvatarReferenceAssetInfoFrame:Clone()
		clone5.Size = UDim2.fromScale(0.225, 0.16)

		for _, v4 in pairs(batchItemDetails or {}) do
			if v4.Id == p4 then
				clone5.TextLabel.Text = v4.Name
			end
		end

		clone2.Parent = clone
		clone3.Parent = clone
		clone4.Parent = clone
		clone5.Parent = clone
		v3[p3] = { p4, clone2, clone3, clone4, clone5 }
	end

	if
		p.Shirt ~= 0
		and v[Enum.AccessoryType.TShirt] == nil
		and v[Enum.AccessoryType.Sweater] == nil
		and v[Enum.AccessoryType.Shirt] == nil
	then
		CreateAssetMarker(
			humanoidModelFromDescription:FindFirstChild("BodyFrontAttachment", true) or humanoidModelFromDescription:FindFirstChild("HumanoidRootPart"),
			p.Shirt
		)
	end

	if p.Pants ~= 0 and v[Enum.AccessoryType.Pants] == nil then
		CreateAssetMarker(
			humanoidModelFromDescription:FindFirstChild("RightKneeRigAttachment", true) or humanoidModelFromDescription:FindFirstChild("Right Leg") or humanoidModelFromDescription:FindFirstChild("RightUpperLeg"),
			p.Pants
		)
	end

	for _, accessory in pairs(humanoidModelFromDescription:GetChildren()) do
		if not (accessory:IsA("Accessory") and accessory:GetAttribute("AssetId")) then
			continue
		end

		if accessory:GetAttribute("IsLayered") then
			CreateAssetMarker(accessory.Handle:FindFirstChildOfClass("Attachment"), accessory:GetAttribute("AssetId"))
		else
			CreateAssetMarker(accessory.Handle, accessory:GetAttribute("AssetId"))
		end
	end

	local steppedConnection = RunService.Stepped:Connect(function()
		if clone.CurrentCamera then
			local v4 = {}
			local v5 = {}

			for attachment, list in pairs(v3) do
				local _, v6, v7, _, _ = table.unpack(list)
				local worldToViewportPoint, v8 = clone.CurrentCamera:WorldToViewportPoint(attachment:IsA("Attachment") and attachment.WorldPosition or attachment.Position)

				if not v8 then
					continue
				end

				v6.Position = UDim2.fromScale(worldToViewportPoint.X, worldToViewportPoint.Y)
				local v9 = worldToViewportPoint.X < 0.5 and 0.25 or 0.75
				local v10 = math.clamp(round(worldToViewportPoint.Y, 0.2), 0.2, 0.8) -- inferred equivalent call
				local udim = UDim2.fromScale(v9, v10)
				v7.Position = udim
				v4[tostring(udim)] = v4[tostring(udim)] or {}
				table.insert(v4[tostring(udim)], attachment)
			end

			for _, v6 in pairs(v4) do
				local v7 = 1e999
				local v8 = nil

				for _, v9 in pairs(v6) do
					local _, v10, v11, _ = table.unpack(v3[v9])
					local v12 = math.abs(v10.Position.Y.Scale - v11.Position.Y.Scale)

					if not (v12 < v7) then
						continue
					end

					v8 = v9
					v7 = v12
				end

				v5[v8] = true
			end

			for k, list in pairs(v3) do
				local _, v6, v7, v8, v9 = table.unpack(list)

				if v5[k] then
					local v10 = v7.AbsolutePosition.X - v6.AbsolutePosition.X
					local v11 = v6.AbsolutePosition.Y - v7.AbsolutePosition.Y
					local v12 = math.sqrt(v10 ^ 2 + v11 ^ 2)
					v8.Size = UDim2.new(0, v8.Size.X.Offset, 0, v12)
					v8.Position = UDim2.fromScale(
						(v6.Position.X.Scale + v7.Position.X.Scale) / 2,
						(v6.Position.Y.Scale + v7.Position.Y.Scale) / 2
					)
					v8.Rotation = 90 - math.deg((math.atan(v11 / v10)))

					if v7.Position.X.Scale < 0.5 then
						v9.LineLeft.Visible = false
						v9.LineRight.Visible = true
						v9.TextLabel.TextXAlignment = Enum.TextXAlignment.Right
						v9.AnchorPoint = Vector2.new(1, 0.5)
					else
						v9.LineLeft.Visible = true
						v9.LineRight.Visible = false
						v9.TextLabel.TextXAlignment = Enum.TextXAlignment.Left
						v9.AnchorPoint = Vector2.new(0, 0.5)
					end

					v9.Position = v7.Position
					v6.Visible = true
					v7.Visible = false
					v8.Visible = true
					v9.Visible = true
				else
					v6.Visible = false
					v7.Visible = false
					v8.Visible = false
					v9.Visible = false
				end
			end
		end
	end)
	clone.Destroying:Once(function()
		steppedConnection:Disconnect()
		steppedConnection = nil
	end)
	local ancestryChangedConnection = nil
	ancestryChangedConnection = clone.AncestryChanged:Connect(function()
		if clone:IsDescendantOf(game.Players.LocalPlayer.PlayerGui) then
			ancestryChangedConnection:Disconnect()
			ancestryChangedConnection = nil
			task.wait(0.05)

			if #humanoidModelFromDescription:WaitForChild("Humanoid"):GetPlayingAnimationTracks() <= 0 then
				local animate = humanoidModelFromDescription:WaitForChild("Animate")
				animate.Disabled = true

				local function PlayIdleAnim(animation1)
					for _, v4 in pairs(humanoidModelFromDescription.Humanoid:GetPlayingAnimationTracks()) do
						if v4.Name == "OutfitIdleAnim" then
							v4:Stop()
						end
					end

					local track = humanoidModelFromDescription.Humanoid:LoadAnimation(animation1)
					track.Looped = true
					track.Priority = Enum.AnimationPriority.Idle
					track.Name = "OutfitIdleAnim"
					track:Play()
				end

				if animate:FindFirstChild("idle") then
					PlayIdleAnim(animate.idle:FindFirstChild("Animation1") or animate.idle:FindFirstChildOfClass("Animation"))
				end

				animate.ChildAdded:Connect(function(child)
					if child.Name == "idle" then
						PlayIdleAnim(child:FindFirstChild("Animation1") or child:FindFirstChildOfClass("Animation"))
					end
				end)
			end
		end
	end)
	return clone
end

return AvatarViewportFactory