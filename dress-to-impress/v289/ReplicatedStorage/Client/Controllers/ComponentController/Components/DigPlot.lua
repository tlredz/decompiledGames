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
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local PlayerAnimationController = require(ReplicatedStorage.Client.Controllers.PlayerAnimationController)
Random.new(os.time())
local v = 0
local v2 = Component.new({
	Tag = "DigPlot",
	Ancestors = { workspace },
	Extensions = {}
})

function v2:RevealReward()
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
	task.delay(0.65, function()
		local proximityPrompt = self.Reward:FindFirstChild("ProximityPrompt", true)
		local remoteEvent = GetRemoteEvent("ClaimChestReward")
		proximityPrompt.Triggered:Connect(function()
			sound:Stop()
			remoteEvent:FireServer(self.RewardNum)
			self.Reward:Destroy()
			v += 1
			task.wait(2)
			NotificationController:Notify(v .. "/7 Chests found", 3)
			self:CleanUp()
		end)
		proximityPrompt.Enabled = true
	end)
end

function v2:Construct()
	self.Plot = self.Instance
	self.ChestModel = self.Plot:WaitForChild("Chest")

	if workspace:GetAttribute("ServerType") ~= "Freeplay" then
		self.Instance:Destroy()
		return
	end

	self.Sand = self.Plot:WaitForChild("Plot")
	self.RewardNum = self.Instance:GetAttribute("RewardNumber")

	if self.RewardNum then
		if not DataController:WaitForMyReplica() then
			warn("Could not load Replica!")
			return
		end

		local treasureChests = DataController:Get("TreasureChests26")
		v = #treasureChests

		if table.find(treasureChests, self.RewardNum) then
			warn("User already fond this chest!")
			self.Instance:Destroy()
		else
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
	else
		warn("No Attribute set for reward!")
		self.Instance:Destroy()
	end
end

function v2:CleanUp()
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

function v2.Start(_) end

function v2.SteppedUpdate(_, _: number) end

function v2:Destroy()
	self._janitor:Destroy()
end

return v2