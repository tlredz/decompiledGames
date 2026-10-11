local createVector = vector.create
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EggConfig = require(ReplicatedStorage.Shared.EggConfig)
local Animals = require(script.Parent.Parent.Animals)
local VariantStyle = require(script.Parent.Parent.Animals.VariantStyle)
local InventoryArrival = require(script.Parent.InventoryArrival)
local Glow = require(script.Parent.Glow)
local Preferences = require(script.Parent.Parent.Settings.Preferences)

local function hop(p)
	local v, v2

	if p < 0.46 then
		v = p / 0.46
		v2 = 1
		return 4 * v * (1 - v) * v2, math.sin(v * 3.141592653589793 * 2) * 0.15707963267948966 * v2
	elseif p < 0.6 then
		v = (p - 0.46) / 0.14
		v2 = 0.18
		return 4 * v * (1 - v) * v2, math.sin(v * 3.141592653589793 * 2) * 0.15707963267948966 * v2
	else
		return 0, 0
	end
end

local function label(clone, name)
	local boundingBox, v = clone:GetBoundingBox()
	local v2 = math.clamp(v.Y / 12, 1, 1.75)
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.fromScale(v2 * 6.2, v2)
	billboardGui.StudsOffsetWorldSpace = Vector3.new(
		0,
		boundingBox.Position.Y + v.Y / 2 - clone.PrimaryPart.Position.Y + v2 * 1.5,
		0
	)
	billboardGui.AlwaysOnTop = true
	billboardGui.Adornee = clone.PrimaryPart
	billboardGui.Parent = clone
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.FredokaOne
	textLabel.TextScaled = true
	local variant = clone:GetAttribute("Variant") or "Default"
	local text = name .. "!" .. VariantStyle.bonus(variant)
	local color = Color3.fromRGB(255, 240, 182)
	textLabel.Text = text
	textLabel.TextColor3 = color
	textLabel.Parent = billboardGui
	VariantStyle.apply(textLabel, variant)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	uiStroke.Thickness = 0.06
	uiStroke.Color = Color3.fromRGB(68, 44, 26)
	uiStroke.Parent = textLabel
	return billboardGui
end

return {
	play = function(p, p2, value, p3, callback)
		if Preferences.hidden(p3 and p3.UserId) then
			if callback then
				callback()
			end
		else
			local Players = game:GetService("Players")
			local v = p3 ~= Players.LocalPlayer
			local claimReveal, v2 = Animals.claimReveal(p2)

			if claimReveal and claimReveal.Parent and claimReveal.PrimaryPart then
				local burst = Glow.burst(
					p,
					value,
					string.sub(value or "", 1, 9) == "Titanic__" and 6.6 or string.sub(value or "", 1, 6) == "Huge__" and 4.4 or 2.2
				)
				local clone = claimReveal:Clone()
				local pivot = claimReveal:GetPivot()
				local boundingBox, v3 = clone:GetBoundingBox()
				local objectSpace = pivot:ToObjectSpace(boundingBox)

				local function floorOffset(p4) -- 2 equivalent calls inferred from this helper
					local v4 = p4 * objectSpace
					return (math.abs(v4.RightVector.Y) * v3.X + math.abs(v4.UpVector.Y) * v3.Y + math.abs(v4.LookVector.Y) * v3.Z) / 2 - v4.Position.Y
				end

				for _, part in clone:GetDescendants() do
					if part:IsA("BasePart") then
						part.LocalTransparencyModifier = 0
					end
				end

				local currentCamera = workspace.CurrentCamera
				local v4 = pivot.Position - createVector(0, 1, 0) * floorOffset(pivot.Rotation) -- inferred equivalent call
				local vector = Vector3.new(p.Position.X, v4.Y, p.Position.Z)
				local vector2

				if currentCamera then
					vector2 = Vector3.new(currentCamera.CFrame.X, vector.Y, currentCamera.CFrame.Z)
				else
					vector2 = vector + createVector(0, 0, 1)
				end

				local rotation

				if (vector2 - vector).Magnitude > 0.001 then
					rotation = CFrame.lookAt(vector, vector2).Rotation
				else
					rotation = pivot.Rotation
				end

				local v5 = math.clamp(
					v3.Y * 0.3,
					1,
					clone:GetAttribute("Titanic") and 7.2 or clone:GetAttribute("Huge") and 4.8 or 2.4
				)

				local function pose(p4)
					local v6, v7, v8, v9

					if p4 < 0.46 then
						v6 = p4 / 0.46
						v7 = 1
						v8 = 4 * v6 * (1 - v6) * v7
						v9 = math.sin(v6 * 3.141592653589793 * 2) * 0.15707963267948966 * v7
					elseif p4 < 0.6 then
						v6 = (p4 - 0.46) / 0.14
						v7 = 0.18
						v8 = 4 * v6 * (1 - v6) * v7
						v9 = math.sin(v6 * 3.141592653589793 * 2) * 0.15707963267948966 * v7
					else
						v9 = 0
						v8 = 0
					end

					local v10 = math.clamp((p4 - 0.6) / 0.4, 0, 1)
					local v11 = v10 * v10 * (3 - v10 * 2)
					local v12 = rotation:Lerp(pivot.Rotation, v11) * CFrame.Angles(0, 0, v9)
					local v13 = vector:Lerp(v4, v11) + createVector(0, 1, 0) * (floorOffset(v12) + v8 * v5) -- inferred equivalent call
					return CFrame.new(v13) * v12, v10 < 0.25
				end

				clone:PivotTo((pose(0)))
				local workspace2 = workspace
				clone.Name = "AnimalHatchReveal"
				clone.Parent = workspace2
				local parent = label(clone, claimReveal.Name)
				local serverTimeNow = workspace:GetServerTimeNow()
				local v6 = math.max(
					0.2,
					(claimReveal:GetAttribute("RevealUntil") or serverTimeNow + EggConfig.AnimalRevealSeconds) - serverTimeNow
				)
				local renderSteppedConnection = nil
				local changedConnection = nil
				local flag = false

				local function complete(stored) -- 2 equivalent calls inferred from this helper
					if flag then
						return
					end

					flag = true

					if renderSteppedConnection then
						renderSteppedConnection:Disconnect()
					end

					if changedConnection then
						changedConnection:Disconnect()
					end

					if stored then
						InventoryArrival.play(clone, claimReveal.Name, callback)
					end

					clone:Destroy()
					v2()

					if not stored and callback then
						callback()
					end
				end

				changedConnection = Preferences.Changed:Connect(function()
					if Preferences.hidden(p3 and p3.UserId) then
						if burst then
							burst.destroy()
						end

						complete(false) -- inferred equivalent call
					end
				end)
				renderSteppedConnection = RunService.RenderStepped:Connect(function()
					if claimReveal.Parent then
						local v7 = math.clamp((workspace:GetServerTimeNow() - serverTimeNow) / v6, 0, 1)
						local v8, enabled = pose(v7)
						clone:PivotTo(v8)
						parent.Enabled = enabled

						if v7 >= 1 then
							complete(not v and claimReveal:GetAttribute("Stored"))
						end
					else
						complete(false) -- inferred equivalent call
					end
				end)
			else
				if v2 then
					v2()
				end

				if callback then
					callback()
				end
			end
		end
	end
}