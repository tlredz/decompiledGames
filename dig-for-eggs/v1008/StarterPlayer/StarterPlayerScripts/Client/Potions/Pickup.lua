local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PotionConfig = require(ReplicatedStorage.Shared.PotionConfig)
local PotionModel = require(ReplicatedStorage.Shared.PotionModel)
local FitFindToCell = require(ReplicatedStorage.Shared.FitFindToCell)
local DiscoveryVFX = require(script.Parent.Parent.DiscoveryVFX)
local Styles = require(script.Parent.Styles)
local Audio = require(script.Parent.Parent.Audio)
local PickupBudget = require(script.Parent.Parent.DiscoveryVFX.PickupBudget)
return {
	play = function(player, p, p2, p3)
		if not PotionConfig.Types[p] then
			return
		end

		local currentCamera = workspace.CurrentCamera
		local v = player == Players.LocalPlayer

		if not v and (not currentCamera or (currentCamera.CFrame.Position - p2.Position).Magnitude > 120) then
			return
		end

		if v then
			Audio.play("OrePickup")
			Audio.rarity("Rare")
		end

		local v2 = PickupBudget.acquire(v)

		if not v2 then
			return
		end

		DiscoveryVFX.burst(Styles[p], p2, p3 * 0.3)
		local v3 = PotionModel.create(p)
		FitFindToCell(v3, p2, p3)
		v3.Parent = workspace
		local pivot = v3:GetPivot()
		local scale = v3:GetScale()
		local total = 0
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			if v3.Parent then
				total += dt
				local v4 = math.clamp(total / 0.48, 0, 1)
				local humanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local v5

				if humanoidRootPart then
					v5 = humanoidRootPart.Position
				else
					v5 = pivot.Position + createVector(0, 1, 0)
				end

				local v6 = pivot.Position:Lerp(v5, v4 * v4) + createVector(0, 1, 0) * math.sin(v4 * 3.141592653589793) * 1.3
				v3:ScaleTo(scale * math.max(0.03, (math.sin(v4 * 3.141592653589793) * 0.2 + 1) * (1 - v4 ^ 3)))
				v3:PivotTo(CFrame.new(v6) * pivot.Rotation * CFrame.Angles(0, v4 * 3.141592653589793 * 1.5, 0))

				if v4 >= 1 then
					renderSteppedConnection:Disconnect()
					v3:Destroy()
					v2()
				end
			else
				renderSteppedConnection:Disconnect()
				v2()
			end
		end)
	end
}