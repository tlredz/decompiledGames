local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TrainingUpgradeConfig = require(ReplicatedStorage.Shared.TrainingUpgradeConfig)
local View = require(script.View)
local Feedback = require(script.Feedback)
local Definitions = require(script.Definitions)
local Owner = require(script.Owner)
local ProductPrices = require(script.Parent.ProductPrices)
local Audio = require(script.Parent.Audio)
local Menu = require(script.Parent.UI.Menu)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local v = {}

		for _, definition in Definitions do
			local v2

			if definition.Config.RemoteFolder then
				v2 = ReplicatedStorage:WaitForChild(definition.Config.RemoteFolder)
			else
				v2 = ReplicatedStorage
			end

			v[definition] = v2:WaitForChild(definition.Config.RemoteName)
		end

		local v2 = {}
		local v3 = nil
		ProductPrices.Changed:Connect(function()
			for _, v4 in v2 do
				View.refresh(v4, localPlayer)
			end
		end)
		local v4 = false

		local function buy(part, p)
			local v5 = v2[part]

			if not v5 or v4 or not View.canBuy(v5, localPlayer) then
				return
			end

			v4 = true
			local success, result = pcall(function()
				local definition = v5.Definition

				if definition.request then
					return definition.request(v[definition], part, p, v5.CurrentLevel)
				end

				return v[definition]:InvokeServer(part, p, v5.CurrentLevel)
			end)
			v4 = false
			Audio.result((not success or type(result) ~= "table") and "Failed" or result.Code)

			if v2[part] ~= v5 or not View.canBuy(v5, localPlayer) then
				return
			end

			View.refresh(v5, localPlayer)
			Feedback.show(v5, (not success or type(result) ~= "table") and "Failed" or result.Code)
		end

		local function add(part, p)
			if v2[part] or not part:IsA("BasePart") then
				return
			end

			local v5 = View.create(part, playerGui, p)
			v2[part] = v5
			v5.Cash.Activated:Connect(function()
				buy(part, "Cash")
			end)
			v5.Robux.Activated:Connect(function()
				buy(part, "Robux")
			end)
			v5.DisconnectOwner = Owner.watch(part, function(owner)
				v5.Owner = owner
				View.refresh(v5, localPlayer)
			end)
		end

		for _, definition in Definitions do
			local signTag = definition.Config.SignTag
			local v5 = definition
			CollectionService:GetInstanceAddedSignal(signTag):Connect(function(p)
				add(p, v5)
			end)
			CollectionService:GetInstanceRemovedSignal(signTag):Connect(function(p)
				local v6 = v2[p]

				if v6 then
					View.destroy(v6)
					v2[p] = nil
				end

				if v3 == p then
					v3 = nil
				end
			end)

			for _, v6 in CollectionService:GetTagged(signTag) do
				add(v6, definition)
			end
		end

		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.15 then
				return
			end

			total = 0
			v3 = nil
			local v5 = 1e999
			local currentCamera = workspace.CurrentCamera
			local character = localPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if
				currentCamera
				and humanoidRootPart
				and humanoidRootPart.Position.Y >= 0
				and humanoid
				and humanoid.Health > 0
				and not Menu.isAnyOpen()
			then
				for k, v6 in v2 do
					if not View.canBuy(v6, localPlayer) then
						continue
					end

					local _, v7 = currentCamera:WorldToViewportPoint(k.Position)

					if
						not v7
						or (currentCamera.CFrame.Position - k.Position).Magnitude > TrainingUpgradeConfig.SignViewDistance
					then
						continue
					end

					local magnitude = (humanoidRootPart.Position - k.Position).Magnitude

					if not (magnitude < v5) then
						continue
					end

					v3 = k
					v5 = magnitude
				end
			end

			local v6 = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad

			for k, v7 in v2 do
				View.glyphs(v7, v6 and k == v3)
			end
		end)
		ContextActionService:BindAction("WorldUpgradeButtons", function(_, p, p2)
			if
				not v3
				or not View.canBuy(v2[v3], localPlayer)
				or Menu.isAnyOpen()
				or GuiService.MenuIsOpen
				or GuiService.SelectedObject
				or UserInputService:GetFocusedTextBox()
			then
				return Enum.ContextActionResult.Pass
			end

			if p2.KeyCode == Enum.KeyCode.ButtonY and not v2[v3].Definition.Product then
				return Enum.ContextActionResult.Pass
			end

			if p == Enum.UserInputState.Begin then
				task.spawn(buy, v3, p2.KeyCode == Enum.KeyCode.ButtonX and "Cash" or "Robux")
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY)
	end
}