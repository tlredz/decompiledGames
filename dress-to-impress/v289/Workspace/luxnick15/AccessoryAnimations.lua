local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local value = ReplicatedStorage.Assets:WaitForChild("AccessoryAnimationConfiguration"):WaitForChild("Character").Value
	or script.Parent
local humanoid = value:WaitForChild("Humanoid")
local AccessoryAnimations = require(ReplicatedStorage.Content.AccessoryAnimations)
local gender = value:FindFirstChild("Gender")
local value2 = gender and gender.Value
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)

local function fn(child)
	task.wait(0.1)

	if child.Parent == nil then
		return
	end

	local settings = child:FindFirstChild("Settings")
	local animationId = nil
	local animationId2 = nil

	if settings then
		if settings:FindFirstChild("PlayAnimation") then
			animationId = AccessoryAnimations[settings.PlayAnimation.Value]
		end

		if settings:FindFirstChild("ItemAnimation") then
			animationId2 = AccessoryAnimations[settings.ItemAnimation.Value]
		end
	end

	if animationId then
		local animation = Instance.new("Animation")
		animation.AnimationId = animationId
		local track = humanoid:LoadAnimation(animation)

		if child.Settings.PlayAnimation:GetAttribute("Priority") then
			track.Priority = Enum.AnimationPriority[child.Settings.PlayAnimation:GetAttribute("Priority")]
		else
			track.Priority = Enum.AnimationPriority.Action3
		end

		track.Looped = true
		track:Play()
		animation:Destroy()
		child:GetPropertyChangedSignal("Parent"):Connect(function()
			if child.Parent == nil then
				track:Stop()
				track:Destroy()
			end
		end)
	end

	if animationId2 then
		local animationController = child:FindFirstChild("AnimationController", true)

		if animationController and animationController:FindFirstChild("Animator") then
			local animation = Instance.new("Animation")
			animation.AnimationId = animationId2
			local track = animationController.Animator:LoadAnimation(animation)

			if child.Settings.PlayAnimation:GetAttribute("Priority") then
				track.Priority = Enum.AnimationPriority[child.Settings.PlayAnimation:GetAttribute("Priority")]
			else
				track.Priority = Enum.AnimationPriority.Action3
			end

			track.Looped = true
			track:Play()
			animation:Destroy()
			child:GetPropertyChangedSignal("Parent"):Connect(function()
				if child.Parent == nil then
					track:Stop()
					track:Destroy()
				end
			end)
		end
	end

	if child.Name == "S26 Octopus Squishy" then
		local v = 0
		local now = 0
		local v2 = {}
		local v3 = {}

		if value2 == "Woman" then
			table.insert(v2, { id = AccessoryAnimations.Squishie_Squish_F1 })
			table.insert(v2, { id = AccessoryAnimations.Squishie_Squish_F2 })
		elseif value2 == "Man" then
			table.insert(v2, { id = AccessoryAnimations.Squishie_Squish_M1 })
			table.insert(v2, { id = AccessoryAnimations.Squishie_Squish_M2 })
		end

		table.insert(v3, { id = AccessoryAnimations.Squishie_Squish_1 })
		table.insert(v3, { id = AccessoryAnimations.Squishie_Squish_2 })

		for _, v4 in v2 do
			local animation = Instance.new("Animation")
			animation.AnimationId = v4.id
			local track = humanoid:LoadAnimation(animation)
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = false
			v4.anim = animation
			v4.track = track
		end

		local animationController = child:FindFirstChild("AnimationController", true)

		if animationController and animationController:FindFirstChild("Animator") then
			for _, v4 in v3 do
				local animation = Instance.new("Animation")
				animation.AnimationId = v4.id
				local track = animationController.Animator:LoadAnimation(animation)
				track.Priority = Enum.AnimationPriority.Action4
				track.Looped = false
				v4.anim = animation
				v4.track = track
			end
		end

		local connections = {}
		local clone = ReplicatedStorage.Assets.SquishGui:Clone()
		clone.Parent = LocalPlayer.PlayerGui
		table.insert(connections, clone.Squish.Button.Activated:Connect(function()
			if tick() - now < 1 then
				return
			end

			now = tick()

			if v == 1 then
				v = 2
			else
				v = 1
			end

			for k, v4 in v3 do
				if k == v then
					v4.track:Play()
				else
					v4.track:Stop()
				end
			end

			for k, v4 in v2 do
				if k == v then
					v4.track:Play()
				else
					v4.track:Stop()
				end
			end

			GetRemoteEvent("PlaySquishSound"):FireServer(child, v)

			if workspace.ActiveClones:FindFirstChild(LocalPlayer.Name) then
				GetRemoteEvent("CloneSquishy"):FireServer()
			end
		end))
		child:GetPropertyChangedSignal("Parent"):Connect(function()
			if child.Parent == nil then
				for _, connection in connections do
					connection:Disconnect()
				end

				for _, v4 in v3 do
					v4.anim:Destroy()
					v4.track:Stop()
					v4.track:Destroy()
				end

				for _, v4 in v2 do
					v4.anim:Destroy()
					v4.track:Stop()
					v4.track:Destroy()
				end

				clone:Destroy()
			end
		end)
	end
end

local equippedAccessories = value:WaitForChild("EquippedAccessories")
equippedAccessories.ChildAdded:Connect(function(child)
	fn(child)
end)

for _, child in ipairs(equippedAccessories:GetChildren()) do
	fn(child)
end