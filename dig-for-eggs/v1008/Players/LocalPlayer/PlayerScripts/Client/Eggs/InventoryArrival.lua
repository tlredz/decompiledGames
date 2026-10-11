local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggConfig = require(ReplicatedStorage.Shared.EggConfig)
local Preview = require(script.Parent.Parent.Market.Preview)
local InventoryTarget = require(script.Parent.Parent.Dirt.InventoryTarget)
local Audio = require(script.Parent.Parent.Audio)
return {
	play = function(instance, p, p2)
		local function complete()
			local v = p2
			p2 = nil

			if v then
				v()
			end
		end

		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

			if playerGui then
				local worldToViewportPoint, v = currentCamera:WorldToViewportPoint(instance:GetBoundingBox().Position)
				local viewportSize = currentCamera.ViewportSize
				local vector

				if v then
					vector = Vector2.new(
						worldToViewportPoint.X / viewportSize.X,
						worldToViewportPoint.Y / viewportSize.Y
					)
				else
					vector = Vector2.new(0.5, 0.45)
				end

				local vector2 = Vector2.new(math.clamp(vector.X, 0.06, 0.94), (math.clamp(vector.Y, 0.08, 0.9)))
				local screenGui = Instance.new("ScreenGui")
				screenGui.Name = "PetInventoryArrival"
				screenGui.IgnoreGuiInset = true
				screenGui.ResetOnSpawn = false
				screenGui.DisplayOrder = 75
				screenGui.Parent = playerGui
				Debris:AddItem(screenGui, 2)
				local frame = Instance.new("Frame")
				frame.Name = "Pet"
				frame.BackgroundTransparency = 1
				frame.BorderSizePixel = 0
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				frame.Parent = screenGui
				local folder = Preview.create(frame, instance, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1), 2)
				folder.Active = false
				folder.Interactable = false
				folder.Selectable = false

				for _, descendant in folder:GetDescendants() do
					if descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui") then
						descendant:Destroy()
					end
				end

				local frame2 = Instance.new("Frame")
				local vector3 = Vector2.new(0.5, 0.5)
				frame2.BackgroundTransparency = 1
				frame2.BorderSizePixel = 0
				frame2.AnchorPoint = vector3
				frame2.Visible = false
				frame2.Parent = screenGui
				local uiCorner = Instance.new("UICorner")
				uiCorner.CornerRadius = UDim.new(0.5, 0)
				uiCorner.Parent = frame2
				local uiStroke = Instance.new("UIStroke")
				local scaledSize = Enum.StrokeSizingMode.ScaledSize
				local color = Color3.fromRGB(199, 140, 255)
				uiStroke.StrokeSizingMode = scaledSize
				uiStroke.Thickness = 0.055
				uiStroke.Color = color
				uiStroke.Parent = frame2
				local v2 = 0
				local v3 = 0
				local v4 = InventoryTarget.find(playerGui, p)
				local v5 = false
				local vector4 = Vector2.new(0.5, 0.93)
				local v6 = 50
				local renderSteppedConnection = nil
				renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
					if screenGui.Parent then
						local v7 = v2 + dt
						local v8 = v3 + dt
						v2 = v7
						v3 = v8
						currentCamera = workspace.CurrentCamera

						if currentCamera then
							viewportSize = currentCamera.ViewportSize

							if v3 >= 0.1 and not v5 then
								v4 = InventoryTarget.find(playerGui, p)
								v3 = 0
							end

							if InventoryTarget.visible(v4) then
								local v9 = v4.AbsolutePosition + v4.AbsoluteSize / 2
								vector4 = Vector2.new(v9.X / viewportSize.X, v9.Y / viewportSize.Y)
								v6 = math.min(v4.AbsoluteSize.X, v4.AbsoluteSize.Y)
							end

							local v9 = EggConfig.InventoryArrivalSeconds * 0.72
							local v10 = math.clamp(v2 / v9, 0, 1)
							local value = TweenService:GetValue(v10, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
							local v11 = vector2:Lerp(vector4, value) - Vector2.new(0, math.sin(v10 * 3.141592653589793) * 0.12)
							local v12 = math.min(viewportSize.X, viewportSize.Y) * 0.3 * (1 - value) + v6 * value
							local v13 = frame
							local v14 = frame
							local udim = UDim2.fromScale(v11.X, v11.Y)
							local udim2 = UDim2.fromScale(v12 / viewportSize.X, v12 / viewportSize.Y)
							v13.Position = udim
							v14.Size = udim2
							frame.Rotation = math.sin(v10 * 3.141592653589793) * 12

							if not (v10 >= 1) then
								return
							end

							if not v5 then
								v5 = true
								frame.Visible = false
								frame2.Visible = true
								Audio.play("Equip")
							end

							local transparency = math.clamp((v2 - v9) / (EggConfig.InventoryArrivalSeconds - v9), 0, 1)
							local v15 = v6 * (transparency * 0.65 + 1)
							local parent = frame2
							local parent2 = frame2
							local udim3 = UDim2.fromScale(vector4.X, vector4.Y)
							local udim4 = UDim2.fromScale(v15 / viewportSize.X, v15 / viewportSize.Y)
							parent.Position = udim3
							parent2.Size = udim4
							uiStroke.Transparency = transparency

							if transparency >= 1 then
								renderSteppedConnection:Disconnect()
								screenGui:Destroy()
								local v16 = p2
								p2 = nil

								if v16 then
									v16()
								end
							end

							return
						else
							screenGui:Destroy()
						end
					end

					renderSteppedConnection:Disconnect()
					local v7 = p2
					p2 = nil

					if v7 then
						v7()
					end
				end)
				return
			end
		end

		local v = p2
		p2 = nil

		if v then
			v()
		end
	end
}