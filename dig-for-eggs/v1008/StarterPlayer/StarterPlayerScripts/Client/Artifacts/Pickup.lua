local createVector = vector.create
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ArtifactModels = require(Shared.ArtifactModels)
local ArtifactCatalog = require(Shared.ArtifactCatalog)
local AnimalRarities = require(Shared.AnimalRarities)
local FitFindToCell = require(Shared.FitFindToCell)
local PickupEffects = require(script.Parent.Parent.Dirt.PickupEffects)
local Aura = require(script.Parent.Aura)
local PickupBudget = require(script.Parent.Parent.DiscoveryVFX.PickupBudget)
return {
	play = function(parent, player, pivot, p, p2)
		local kind = ArtifactCatalog.Types[p]

		if not kind then
			return
		end

		local v = player == Players.LocalPlayer
		local currentCamera = workspace.CurrentCamera

		if not v and (not currentCamera or (currentCamera.CFrame.Position - pivot.Position).Magnitude > 100) then
			return
		end

		local color = AnimalRarities.Colors[kind.Rarity]

		local function notify() -- 3 equivalent calls inferred from this helper
			if v then
				PickupEffects.collectItem(kind.Name, color, kind.Rarity)
			end
		end

		local v2 = PickupBudget.acquire(v)

		if v2 then
			local v3 = ArtifactModels.create(p)

			if p2 then
				FitFindToCell(v3, pivot, p2)
				pivot = v3:GetPivot()
			else
				v3:PivotTo(pivot)
			end

			v3.Parent = parent
			local scale = v3:GetScale()
			Aura.burst(pivot, p, not p2 and 1.5 or p2 * 0.38)
			local v4 = Aura.attach(v3, v3.PrimaryPart, kind, { Reveal = false })
			v4.show(true)
			local total = 0
			local renderSteppedConnection = nil
			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				if v3.Parent then
					total += dt
					local v5 = math.clamp(total / 0.48, 0, 1)
					local humanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					local v6

					if humanoidRootPart then
						v6 = humanoidRootPart.Position
					else
						v6 = pivot.Position + createVector(0, 1, 0)
					end

					local v7 = pivot.Position:Lerp(v6, v5 * v5) + createVector(0, 1, 0) * math.sin(v5 * 3.141592653589793) * 1.3
					v3:ScaleTo(scale * math.max(0.03, (math.sin(v5 * 3.141592653589793) * 0.25 + 1) * (1 - v5 ^ 3)))
					v3:PivotTo(CFrame.new(v7) * pivot.Rotation * CFrame.Angles(0, v5 * 3.141592653589793 * 1.5, 0))

					if v5 >= 1 then
						renderSteppedConnection:Disconnect()
						v4.destroy()
						v3:Destroy()
						v2()
						notify() -- inferred equivalent call
					end
				else
					renderSteppedConnection:Disconnect()
					v4.destroy()
					v2()
					notify() -- inferred equivalent call
				end
			end)
		else
			notify() -- inferred equivalent call
		end
	end
}