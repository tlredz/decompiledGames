local UI = require(script.Parent.Parent.UI)
local HealthLayout = require(script.Parent.HealthLayout)
local GuideTargets = require(script.Parent.Parent.UI.GuideTargets)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local DigStats = require(ReplicatedStorage2.Shared.DigStats)
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local MiningRules = require(ReplicatedStorage3.Shared.MiningRules)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
return {
	new = function(parent)
		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "BlockHealth"
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 8
		screenGui.Parent = parent
		local frame = Instance.new("Frame")
		frame.Name = "Layout"
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromScale(1, 1)
		frame.Parent = screenGui
		local v = UI.Panel.create({
			Parent = frame,
			Name = "Health",
			Tone = "Brown",
			CornerRadius = 0.035,
			Position = UDim2.fromScale(0.5, 0.8),
			Size = UDim2.fromScale(0.28, 0.075),
			AspectRatio = 4.5
		})
		local label = UI.Panel.label({
			Parent = v.Content,
			Name = "HealthText",
			Text = "",
			Size = UDim2.fromScale(1, 0.6),
			ZIndex = 6
		})
		local frame2 = Instance.new("Frame")
		frame2.BackgroundColor3 = Color3.fromRGB(40, 24, 15)
		frame2.BorderSizePixel = 0
		local udim = UDim2.fromScale(0.02, 0.72)
		local udim2 = UDim2.fromScale(0.96, 0.2)
		frame2.Position = udim
		frame2.Size = udim2
		local content = v.Content
		frame2.ZIndex = 6
		frame2.Parent = content
		local frame3 = Instance.new("Frame")
		frame3.BackgroundColor3 = Color3.fromRGB(85, 255, 34)
		frame3.BorderSizePixel = 0
		frame3.Size = UDim2.fromScale(1, 1)
		frame3.ZIndex = 7
		frame3.Parent = frame2
		local selectionBox = Instance.new("SelectionBox")
		selectionBox.Name = "TargetCube"
		selectionBox.LineThickness = 0.1
		selectionBox.Color3 = Color3.fromRGB(255, 235, 98)
		selectionBox.SurfaceTransparency = 1
		selectionBox.Parent = screenGui
		local label2 = UI.Panel.label({
			Parent = frame,
			Name = "PowerHint",
			Text = "",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.85),
			Size = UDim2.fromScale(0.5, 0.035),
			ZIndex = 9,
			StrokeColor = Color3.new()
		})
		local label3 = UI.Panel.label({
			Parent = frame,
			Name = "TargetName",
			Text = "",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.75),
			Size = UDim2.fromScale(0.48, 0.04),
			ZIndex = 9,
			StrokeColor = Color3.new()
		})
		local text = nil
		local v2 = 0
		local class = {
			Notify = function(_, p)
				local v3 = os.clock() + 2
				text = p
				v2 = v3
			end,
			Update = function(self, instance)
				HealthLayout.update(parent, frame, v.Root, label3, label2)
				local health = instance and instance.Parent and instance:GetAttribute("Health")
				local maxHealth = instance and instance:GetAttribute("MaxHealth")
				local visible

				if type(health) == "number" and type(maxHealth) == "number" then
					visible = maxHealth > 0
				else
					visible = false
				end

				v.Root.Visible = visible
				label3.Visible = visible
				label2.Visible = os.clock() < v2

				if os.clock() < v2 then
					label2.Text = text
				end

				local digCue, v3 = GuideTargets.getDigCue()
				local adornee

				if digCue then
					adornee = digCue
				elseif visible then
					adornee = instance
				end

				selectionBox.Adornee = adornee
				selectionBox.Transparency = not digCue and 0 or 0.12 + 0.78 * (1 - v3)
				selectionBox.LineThickness = not digCue and 0.1 or 0.1 + 0.04 * v3

				if adornee then
					local v4 = selectionBox
					local color

					if adornee:GetAttribute("FindKind") then
						color = adornee.Color
					else
						color = Color3.fromRGB(255, 235, 98)
					end

					v4.Color3 = color
				end

				if visible then
					local v4 = math.max(1, DigStats.hitDamage(LocalPlayer))
					local now = os.clock()

					if v2 <= now then
						label2.Visible = MiningRules.isSlow(health, v4)
						label2.Text = label2.Visible
							and "Slow digging — train Power or upgrade your shovel to dig faster."
							or ""
					end

					label3.Text = instance:GetAttribute("MaterialName") or ""
					local v5 = label3
					local textColor

					if instance:GetAttribute("FindKind") then
						textColor = instance.Color
					else
						textColor = Color3.new(1, 1, 1)
					end

					v5.TextColor3 = textColor
					label.Text = `{FormatNumber((math.ceil(health)))} / {FormatNumber(maxHealth)}`
					frame3.Size = UDim2.fromScale(math.clamp(health / maxHealth, 0, 1), 1)
				end
			end
		}
		class:Update(nil)
		return class
	end
}