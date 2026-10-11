local createVector = vector.create
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local AnimalIncomeConfig = require(Shared.AnimalIncomeConfig)
local FormatNumber = require(Shared.FormatNumber)
return {
	create = function(parent, p)
		local v = p.Size.X.Scale / 6.2
		local billboardGui = Instance.new("BillboardGui")
		local primaryPart = parent.PrimaryPart
		billboardGui.Name = "AnimalIncomePopup"
		billboardGui.Adornee = primaryPart
		billboardGui.Size = UDim2.fromScale(5.2 * v, 1.3 * v)
		local popupDistance = AnimalIncomeConfig.PopupDistance
		billboardGui.AlwaysOnTop = true
		billboardGui.LightInfluence = 0
		billboardGui.MaxDistance = popupDistance
		billboardGui.Enabled = false
		billboardGui.Parent = parent
		local studsOffsetWorldSpace = p.StudsOffsetWorldSpace + Vector3.new(0, 1.65 * v, 0)
		local frame = Instance.new("Frame")
		local vector = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.5)
		frame.AnchorPoint = vector
		frame.Position = udim
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundTransparency = 1
		frame.Parent = billboardGui
		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.GothamBlack
		textLabel.TextScaled = true
		textLabel.TextColor3 = Color3.fromRGB(80, 255, 27)
		textLabel.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		local color = Color3.new(0, 0, 0)
		uiStroke.Thickness = 0.08
		uiStroke.Color = color
		uiStroke.Parent = textLabel
		local uiScale = Instance.new("UIScale")
		uiScale.Parent = frame
		local count = 0
		local tweens = {}

		local function tween(p2, tweenInfo, p3) -- 4 equivalent calls inferred from this helper
			local tween2 = TweenService:Create(p2, tweenInfo, p3)
			table.insert(tweens, tween2)
			tween2:Play()
		end

		local function stop() -- 3 equivalent calls inferred from this helper
			count += 1

			for _, v2 in tweens do
				v2:Cancel()
			end

			table.clear(tweens)
			billboardGui.Enabled = false
		end

		return {
			play = function(p2, value)
				stop() -- inferred equivalent call
				local v2 = count
				local v3 = value or 1
				local v4 = AnimalIncomeConfig.PopupLifetime / v3
				local v5 = AnimalIncomeConfig.PopupFadeAt / v3
				textLabel.Text = "+$" .. FormatNumber(p2)
				local v6 = uiStroke
				local v7 = uiScale
				textLabel.TextTransparency = 0
				v6.Transparency = 0
				v7.Scale = 0.45
				local v8 = billboardGui
				billboardGui.StudsOffsetWorldSpace = studsOffsetWorldSpace
				v8.Enabled = true
				tween(uiScale, TweenInfo.new(0.16 / v3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { -- inferred equivalent call
					Scale = 1
				})
				tween(billboardGui, TweenInfo.new(v4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { -- inferred equivalent call
					StudsOffsetWorldSpace = studsOffsetWorldSpace + createVector(0, 1, 0) * AnimalIncomeConfig.PopupRise
				})
				task.delay(v5, function()
					if v2 ~= count or not billboardGui.Parent then
						return
					end

					local tweenInfo = TweenInfo.new(v4 - v5)
					tween(textLabel, tweenInfo, { TextTransparency = 1 }) -- inferred equivalent call
					tween(uiStroke, tweenInfo, { Transparency = 1 }) -- inferred equivalent call
				end)
				task.delay(v4, function()
					if v2 == count and billboardGui.Parent then
						stop() -- inferred equivalent call
					end
				end)
			end,
			destroy = function()
				stop() -- inferred equivalent call
				billboardGui:Destroy()
			end
		}
	end
}