local CollectionService = game:GetService("CollectionService")
local LocalPlayer = game.Players.LocalPlayer
local TextChatService = game:GetService("TextChatService")
TextChatService:WaitForChild("TextChannels")

function GetNearestClone()
	local v = 1e999
	local v2 = nil

	for _, v3 in pairs(CollectionService:GetTagged("LocalPlayerNPCClone")) do
		local distanceFromCharacter = LocalPlayer:DistanceFromCharacter(v3.HumanoidRootPart.Position)

		if not (distanceFromCharacter < v) then
			continue
		end

		v2 = v3
		v = distanceFromCharacter
	end

	return v2
end

function CreateClone(cframe)
	LocalPlayer.Character.Archivable = true
	local clone = LocalPlayer.Character:Clone()
	LocalPlayer.Character.Archivable = false
	local humanoid = clone:WaitForChild("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

	for _, descendant in pairs(clone:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") or descendant:IsA("Light") or descendant:IsA("BillboardGui") then
			descendant:Destroy()
		elseif descendant.Name == "OriginalSize" then
			local accessory = descendant:FindFirstAncestorOfClass("Accessory")

			if accessory and accessory:GetAttribute("ModifiedScale") then
				descendant:Destroy()
				local child = LocalPlayer.Character:FindFirstChild(accessory.Name)

				if child then
					pcall(function()
						accessory.Handle.Size = child.Handle.Size
					end)
					task.delay(0.1, function()
						accessory.Handle.Size = child.Handle.Size
						task.wait(0.5)
						accessory.Handle.Size = child.Handle.Size
						task.wait(0.5)
						accessory.Handle.Size = child.Handle.Size
					end)
				end
			end
		elseif descendant.Name == "OriginalPosition" then
			local accessory = descendant:FindFirstAncestorOfClass("Accessory")

			if accessory and accessory:GetAttribute("ModifiedAttachmentCFrame") then
				descendant:Destroy()
				local child = LocalPlayer.Character:FindFirstChild(accessory.Name)

				if child and child:FindFirstChild("Handle") then
					local cframe2 = child.Handle.CFrame
					accessory.Handle.CFrame = cframe2
					task.delay(0.1, function()
						accessory.Handle.CFrame = cframe2
						task.wait(0.5)
						accessory.Handle.CFrame = cframe2
						task.wait(0.5)
						accessory.Handle.CFrame = cframe2
					end)
				end
			end
		end
	end

	for _, part in pairs(LocalPlayer.Character:GetChildren()) do
		if part:IsA("BasePart") then
			clone[part.Name].LocalTransparencyModifier = part.LocalTransparencyModifier
		end
	end

	if cframe then
		clone.HumanoidRootPart.CFrame = cframe
	end

	CollectionService:AddTag(clone, "LocalPlayerNPCClone")
	clone.Name = "LocalPlayerClone"
	clone.Parent = workspace
	task.delay(0.25, function()
		for _, motor6D in pairs(clone:GetDescendants()) do
			if not motor6D:IsA("Motor6D") then
				continue
			end

			local motor6D2 = LocalPlayer.Character:FindFirstChild(motor6D.Name, true)

			if not (motor6D2 and motor6D2:IsA("Motor6D")) then
				continue
			end

			motor6D.C0 = motor6D2.C0
			motor6D.C1 = motor6D2.C1
		end
	end)
	local animator = clone.Humanoid:FindFirstChild("Animator") or Instance.new("Animator", clone.Humanoid)

	for _, v in pairs(LocalPlayer.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
		local track = animator:LoadAnimation(v.Animation)
		track.Looped = v.Looped
		track.Priority = v.Priority
		track.Name = "CLONE_CREATION_ANIMATIONS"
		track.Animation:SetAttribute("StartWeight", v.WeightTarget)
		track:Play(0, v.WeightTarget, v.Speed)
	end

	return clone
end

function SyncClones(items)
	local animators = {}

	for _, item in pairs(items) do
		table.insert(animators, item.Humanoid.Animator)

		for _, v in pairs(item.Humanoid.Animator:GetPlayingAnimationTracks()) do
			if v.Name == "SYNCED_TO_LOCAL_PLAYER" then
				v:Stop()
			elseif v.Name == "CLONE_CREATION_ANIMATIONS" then
				v:AdjustWeight(0.0001)
			end
		end
	end

	for _, animator in pairs(animators) do
		for _, v in pairs(LocalPlayer.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
			local track = animator:LoadAnimation(v.Animation)
			track.Name = "SYNCED_TO_LOCAL_PLAYER"
			track.Looped = true
			track:Play(0, v.WeightTarget, v.Speed)
			track.Priority = v.Priority
			track.TimePosition = v.TimePosition
		end
	end
end

function UnsyncClones(items)
	for _, item in pairs(items) do
		for _, v in pairs(item.Humanoid.Animator:GetPlayingAnimationTracks()) do
			if v.Name == "SYNCED_TO_LOCAL_PLAYER" then
				v:Stop()
			elseif v.Name == "CLONE_CREATION_ANIMATIONS" then
				v:AdjustWeight(v.Animation:GetAttribute("StartWeight") or 1)
			end
		end
	end
end

game.TextChatService.ChatCommands.CreateClone.Triggered:Connect(function(_, _: string)
	CreateClone()
end)
game.TextChatService.ChatCommands.DeleteAllClones.Triggered:Connect(function(_, _: string)
	for _, v in pairs(CollectionService:GetTagged("LocalPlayerNPCClone")) do
		v:Destroy()
	end
end)

for _, v in pairs({
	game.TextChatService.ChatCommands.DeleteNearestClone,
	game.TextChatService.ChatCommands.DeleteNearestClone2
}) do
	v.Triggered:Connect(function(_, _: string)
		local v2 = GetNearestClone()

		if v2 then
			v2:Destroy()
		end
	end)
end

game.TextChatService.ChatCommands.SyncNearestClone.Triggered:Connect(function(_, _: string)
	SyncClones({ GetNearestClone() })
end)
game.TextChatService.ChatCommands.UnsyncNearestClone.Triggered:Connect(function(_, _: string)
	UnsyncClones({ GetNearestClone() })
end)
game.TextChatService.ChatCommands.SyncAllClones.Triggered:Connect(function(_, _: string)
	SyncClones(CollectionService:GetTagged("LocalPlayerNPCClone"))
end)
game.TextChatService.ChatCommands.UnsyncAllClones.Triggered:Connect(function(_, _: string)
	UnsyncClones(CollectionService:GetTagged("LocalPlayerNPCClone"))
end)
game.TextChatService.ChatCommands.UpdateNearestClone.Triggered:Connect(function(_, _: string)
	local v = GetNearestClone()

	if v then
		CreateClone(v:GetPivot())
		v:Destroy()
	end
end)
game.TextChatService.ChatCommands.UpdateAllClones.Triggered:Connect(function(_, _: string)
	for _, v in pairs(CollectionService:GetTagged("LocalPlayerNPCClone")) do
		CreateClone(v:GetPivot())
		v:Destroy()
	end
end)
game.TextChatService.ChatCommands.RenameNearestClone.Triggered:Connect(function(_, value: string)
	local displayName = string.sub(
		value,
		#game.TextChatService.ChatCommands.RenameNearestClone.PrimaryAlias + 2,
		#value
	)
	local v = GetNearestClone()

	if v then
		local humanoid = v.Humanoid
		humanoid.DisplayName = displayName
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	end
end)
game.TextChatService.ChatCommands.UnnameNearestClone.Triggered:Connect(function(_, _: string)
	local v = GetNearestClone()

	if v then
		v.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end)