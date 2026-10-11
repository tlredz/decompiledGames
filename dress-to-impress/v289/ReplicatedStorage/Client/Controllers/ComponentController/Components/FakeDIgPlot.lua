local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Component = require(ReplicatedStorage.Packages.Component)
require(ReplicatedStorage.Packages.Janitor)
require(ReplicatedStorage.Utilities.Spring)
local ModelUtil = require(ReplicatedStorage.Utilities.ModelUtil)
local VFXUtil = require(ReplicatedStorage.Utilities.VFXUtil)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Client.Controllers.NotificationController)
local PlayerAnimationController = require(ReplicatedStorage.Client.Controllers.PlayerAnimationController)
Random.new(os.time())
local v = Component.new({
	Tag = "FakeDigPlot",
	Ancestors = { workspace },
	Extensions = {}
})

function v:Fizzle()
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://106726755388717"
	sound.Looped = true
	sound.RollOffMode = Enum.RollOffMode.Inverse
	sound.Parent = self.ChestModel.PrimaryPart
	sound:Play()
	VFXUtil:EmitAll(self.Reward)
	VFXUtil:ToggleEnable(self.Reward, true)

	for _, part in ipairs(self.Reward:GetChildren()) do
		if not part:IsA("BasePart") then
			continue
		end

		if part.Name == "DecalPart" then
			for _, decal in ipairs(part:GetChildren()) do
				if decal:IsA("Decal") then
					decal.Transparency = 0
				end
			end
		elseif part.Name == "GuiPart" then
			for _, surfaceGui in ipairs(part:GetChildren()) do
				if surfaceGui:IsA("SurfaceGui") then
					surfaceGui.Enabled = true
				end
			end
		else
			part.Transparency = 0
		end
	end

	task.wait(2)
	self:CleanUp()
end

function v:RevealReward()
	local hasReward = self.Plot:GetAttribute("HasReward")
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://106726755388717"
	sound.Looped = true
	sound.RollOffMode = Enum.RollOffMode.Inverse
	sound.Parent = self.ChestModel.PrimaryPart
	sound:Play()
	VFXUtil:EmitAll(self.Reward)
	VFXUtil:ToggleEnable(self.Reward, true)
	CollectionService:AddTag(self.Reward, "Floater")

	for _, part in ipairs(self.Reward:GetChildren()) do
		if not part:IsA("BasePart") then
			continue
		end

		if part.Name == "DecalPart" then
			for _, decal in ipairs(part:GetChildren()) do
				if decal:IsA("Decal") then
					decal.Transparency = 0
				end
			end
		elseif part.Name == "GuiPart" then
			for _, surfaceGui in ipairs(part:GetChildren()) do
				if surfaceGui:IsA("SurfaceGui") then
					surfaceGui.Enabled = true
				end
			end
		else
			part.Transparency = 0
		end
	end

	ModelUtil:TweenModelScale(self.Reward, 1, TweenInfo.new(0.75, Enum.EasingStyle.Back))
	self.Reward.Highlight.Enabled = true

	if hasReward then
		task.delay(0.65, function()
			local proximityPrompt = self.Reward:FindFirstChild("ProximityPrompt", true)
			proximityPrompt.Triggered:Connect(function()
				sound:Stop()
				GetRemoteEvent("GemInteraction"):FireServer("Backrooms")
				self.Reward:Destroy()
				task.wait(2)
				self:CleanUp()
			end)
			proximityPrompt.Enabled = true
			game.Players.LocalPlayer:SetAttribute("BackroomsGem", true)
		end)
		return
	end

	task.wait(1.25)
	sound:Stop()
	TweenService:Create(self.Reward.Highlight, TweenInfo.new(1, Enum.EasingStyle.Linear), {
		FillTransparency = 0
	}):Play()
	task.wait(0.8)
	ModelUtil:TweenModelScale(self.Reward, 0.01, TweenInfo.new(0.5))
	task.wait(0.65)
	self:CleanUp()
end

function v:Construct()
	self.Plot = self.Instance
	self.ChestModel = self.Plot:WaitForChild("Chest")

	if workspace:GetAttribute("ServerType") ~= "Freeplay" then
		self.Instance:Destroy()
		return
	end

	self.Sand = self.Plot:WaitForChild("Plot")
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://123435931208097"
	sound.Parent = self.ChestModel.PrimaryPart
	self.WooshSFX = Instance.new("Sound")
	self.WooshSFX.SoundId = "rbxassetid://135324824045867"
	self.WooshSFX.Volume = 1
	self.WooshSFX.Parent = self.ChestModel.PrimaryPart
	local sound2 = Instance.new("Sound")
	sound2.SoundId = "rbxassetid://134101970308158"
	sound2.Parent = self.ChestModel.PrimaryPart
	self.CloseLid = Instance.new("Sound")
	self.CloseLid.SoundId = "rbxassetid://120484732042461"
	self.CloseLid.Volume = 1.5
	self.CloseLid.PlaybackSpeed = 0.9
	self.CloseLid.Parent = self.ChestModel.PrimaryPart
	self.Completed = false
	self.holdStart = nil
	self.Holding = false
	self.Reward = self.Plot:WaitForChild("Reward")
	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.ActionText = "Dig"
	proximityPrompt.ObjectText = "Dirt"
	proximityPrompt.HoldDuration = 2.5
	proximityPrompt.RequiresLineOfSight = false
	proximityPrompt.MaxActivationDistance = 5
	proximityPrompt:SetAttribute("Theme", "Quest")
	proximityPrompt.Style = Enum.ProximityPromptStyle.Custom
	proximityPrompt.PromptButtonHoldBegan:Connect(function(_)
		self.HoldStart = tick()
		self.Holding = true
		sound2:Resume()
		VFXUtil:ToggleEnable(self.Plot.Emitter, true)
		PlayerAnimationController:FreezeCharacter(true)
		PlayerAnimationController:Play("Dig")
	end)
	proximityPrompt.PromptButtonHoldEnded:Connect(function(_)
		self.Holding = false
		sound2:Stop()
		PlayerAnimationController:Stop("Dig")
		PlayerAnimationController:FreezeCharacter(false)

		if self.Completed then
			return
		end

		VFXUtil:ToggleEnable(self.Plot.Emitter, false)
	end)
	proximityPrompt.Triggered:Connect(function(_)
		if self.Completed then
			return
		end

		self.Completed = true
		proximityPrompt.Enabled = false
		PlayerAnimationController:Stop("Dig")
		PlayerAnimationController:FreezeCharacter(false)
		VFXUtil:EmitAll(self.Plot.Emitter)
		VFXUtil:ToggleEnable(self.Plot.Emitter, true)
		TweenService:Create(self.Sand, TweenInfo.new(1, Enum.EasingStyle.Linear), {
			Size = Vector3.new(0)
		}):Play()
		ModelUtil:TweenModelScale(self.ChestModel, 0.75, TweenInfo.new(0.95, Enum.EasingStyle.Back))
		self.WooshSFX:Play()
		ModelUtil:TweenModel(
			self.ChestModel,
			self.Plot.DigUpSpot.CFrame,
			TweenInfo.new(1.1, Enum.EasingStyle.Back),
			function()
				VFXUtil:ToggleEnable(self.Sand, false)
				VFXUtil:ToggleEnable(self.Plot.Emitter, false)
				sound:Play()
				self.ClosedSpot = self.ChestModel.Top.PrimaryPart.CFrame
				ModelUtil:TweenModel(
					self.ChestModel.Top,
					self.ChestModel.OpenedHinge.CFrame,
					TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					function()
						self:RevealReward()
					end
				)
			end
		)
	end)
	proximityPrompt.Parent = self.Plot:WaitForChild("Attachment")
end

function v:CleanUp()
	VFXUtil:ToggleEnable(self.Instance.Emitter, false)
	task.delay(0.2, function()
		self.CloseLid:Play()
		task.wait(1.15)
		self.WooshSFX.PlaybackSpeed = 2
		self.WooshSFX:Play()
	end)
	ModelUtil:TweenModel(
		self.ChestModel.Top,
		self.ClosedSpot,
		TweenInfo.new(0.85, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		function()
			ModelUtil:TweenModelScale(
				self.ChestModel,
				0.05,
				TweenInfo.new(1, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			)
			ModelUtil:TweenModel(
				self.ChestModel,
				self.Instance.DigUpSpot.CFrame - createVector(0, 3, 0),
				TweenInfo.new(1.25, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				function()
					self.Instance:Destroy()
				end
			)
		end
	)
end

function v.Start(_) end

function v.SteppedUpdate(_, _: number) end

function v:Destroy()
	self._janitor:Destroy()
end

return v