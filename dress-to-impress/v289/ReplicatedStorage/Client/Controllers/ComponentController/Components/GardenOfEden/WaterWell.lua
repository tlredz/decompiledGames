local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Assets = ReplicatedStorage:WaitForChild("Assets")
local ProximityPrompt = Assets:WaitForChild("ProximityPrompt")
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
require(ReplicatedStorage.Client.Controllers.ToolbarController)
local WateringCan = require(ReplicatedStorage.Client.Modules.WateringCan)
local Component = require(ReplicatedStorage.Packages.Component)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ToolbarController = require(ReplicatedStorage.Client.Controllers.ToolbarController)
require(ReplicatedStorage.Content.Tool)
local remoteEvent = GetRemoteEvent("UpdateWateringCanPercentage")
local WaterFill = Assets.Animations.GardenOfEden.WaterFill
local Computed = Fusion.Computed
local Hydrate = Fusion.Hydrate
local v = Component.new({
	Tag = "WaterWell",
	Ancestors = { workspace },
	Extensions = {}
})
v.PercentagePerSecond = 15

local function getWateringCanComponent(p) -- 3 equivalent calls inferred from this helper
	for _, v2 in WateringCan.getAll() do
		if v2.Owner == p then
			return v2
		end
	end

	return nil
end

function v:Construct()
	self.StartTime = nil
	self.Janitor = Janitor.new()
	self.IsHoveredOver = Fusion.Value(false)
	self.WateringCanTool = ToolbarController:BindByName("Watering Can")
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 10
	clickDetector.CursorIcon = "none"
	clickDetector.Parent = self.Instance.Parent
	local highlight = Instance.new("Highlight")
	highlight.Adornee = self.Instance.Parent
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 0
	local clone = ProximityPrompt:Clone()
	clone.ActionText = "Fill Poison Can"
	clone.ObjectText = "Poison Well"
	clone.RequiresLineOfSight = false
	clone.MaxActivationDistance = 5
	clone.HoldDuration = 100 / self.PercentagePerSecond
	clone:SetAttribute("Theme", "GardenOfEden")
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://139702026782650"

	local function beginRefill(player)
		if player ~= Players.LocalPlayer then
			return
		end

		if ToolbarController:HasEquippedToolWithName("Watering Can") == false then
			NotificationController:Notify("You need a Watering Can equipped to use this!", 3)
			return
		end

		local wateringCanComponent = getWateringCanComponent(player) -- inferred equivalent call

		if not wateringCanComponent then
			NotificationController:Notify("You need to have a Watering Can first!", 3)
		elseif not self.StartTime then
			self.StartTime = DateTime.now().UnixTimestampMillis
			clone.HoldDuration = (100 - wateringCanComponent.PercentageFull) / self.PercentagePerSecond
			local heartbeatConnection = RunService.Heartbeat:Connect(function(_: number)
				wateringCanComponent:UpdatePercentageFull(100)
			end)
			local track = nil

			if player.Character then
				local humanoid = player.Character:FindFirstChildOfClass("Humanoid")

				if humanoid then
					local animator = humanoid:FindFirstChildOfClass("Animator")

					if animator then
						track = animator:LoadAnimation(WaterFill)
						track.Looped = true
						track:Play()
					end
				end
			end

			self.Janitor:Add(function()
				heartbeatConnection:Disconnect()

				if track then
					track:Stop()
				end
			end, true, "UpdatePercentage")
		end
	end

	local function endRefill(localPlayer) -- 2 equivalent calls inferred from this helper
		if localPlayer ~= Players.LocalPlayer then
			return
		end

		if self.StartTime then
			local wateringCanComponent = getWateringCanComponent(localPlayer) -- inferred equivalent call
			self.Janitor:Remove("UpdatePercentage")

			if wateringCanComponent then
				remoteEvent:FireServer(wateringCanComponent.PercentageFull)
			end

			sound:Play()
			self.StartTime = nil
		end
	end

	clone.PromptButtonHoldBegan:Connect(function(p)
		beginRefill(p)
	end)
	clone.PromptButtonHoldEnded:Connect(function(p)
		if p ~= Players.LocalPlayer then
			return
		end

		if self.StartTime then
			local wateringCanComponent = getWateringCanComponent(p) -- inferred equivalent call
			self.Janitor:Remove("UpdatePercentage")

			if wateringCanComponent then
				remoteEvent:FireServer(wateringCanComponent.PercentageFull)
			end

			sound:Play()
			self.StartTime = nil
		end
	end)
	clone.Parent = self.Instance
	sound.Parent = self.Instance
	self.Janitor:Add(UserInputService.InputBegan:Connect(function(input, _: boolean)
		if not self.IsHoveredOver:get() then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			beginRefill(Players.LocalPlayer)
		end
	end))
	self.Janitor:Add(UserInputService.InputEnded:Connect(function(input, _: boolean)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			endRefill(Players.LocalPlayer) -- inferred equivalent call
		end
	end))
	clickDetector.MouseHoverEnter:Connect(function()
		self.IsHoveredOver:set(true)
	end)
	clickDetector.MouseHoverLeave:Connect(function()
		self.IsHoveredOver:set(false)
	end)
	Fusion.Observer(self.IsHoveredOver):onChange(function()
		highlight.Parent = self.IsHoveredOver:get() and self.Instance.Parent or nil

		if not self.IsHoveredOver:get() then
			endRefill(Players.LocalPlayer) -- inferred equivalent call
		end
	end)
	Hydrate(highlight)({
		Enabled = Computed(function()
			local v2 = self.WateringCanTool:get()

			if v2 then
				return v2.Equipped
			end

			return false
		end)
	})
end

function v:Stop()
	self.Janitor:Destroy()
end

return v