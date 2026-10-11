local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalRarities = require(ReplicatedStorage.Shared.AnimalRarities)
local color = Color3.new(1, 1, 1)
local v = {
	Uncommon = Color3.fromRGB(20, 190, 93),
	Rare = Color3.fromRGB(69, 80, 235),
	Epic = Color3.fromRGB(113, 55, 226),
	Legendary = Color3.fromRGB(255, 130, 27),
	Mythic = Color3.fromRGB(213, 32, 108),
	Cosmic = Color3.fromRGB(151, 77, 255),
	Secret = Color3.fromRGB(164, 128, 235)
}
local colorSequences = {}

local function palette(eventStyleRarity)
	if colorSequences[eventStyleRarity] then
		return colorSequences[eventStyleRarity]
	end

	local v2 = AnimalRarities.Colors[eventStyleRarity] or color
	local colorSequence = ColorSequence.new({
		ColorSequenceKeypoint.new(0, v2:Lerp(color, 0.5)),
		ColorSequenceKeypoint.new(0.35, v2:Lerp(color, 0.18)),
		ColorSequenceKeypoint.new(0.48, v2:Lerp(color, 0.85)),
		ColorSequenceKeypoint.new(0.62, v2),
		ColorSequenceKeypoint.new(1, v[eventStyleRarity] or v2)
	})
	colorSequences[eventStyleRarity] = colorSequence
	return colorSequence
end

return {
	apply = function(self, eventStyleRarity)
		if self:GetAttribute("EventStyleRarity") == eventStyleRarity then
			return
		end

		self:SetAttribute("EventStyleRarity", eventStyleRarity)
		self.TextColor3 = color
		local uiStroke = self:FindFirstChildOfClass("UIStroke")

		if uiStroke then
			local color2 = Color3.fromRGB(15, 12, 27)
			uiStroke.Thickness = 0.08
			uiStroke.Color = color2
		end

		local v2 = self:FindFirstChild("EventRarityGradient")

		if not v2 then
			v2 = Instance.new("UIGradient")
			v2.Name = "EventRarityGradient"
			v2.Rotation = 75
			v2.Offset = Vector2.new(-0.12, -0.1)
			v2.Parent = self
			local tween = TweenService:Create(
				v2,
				TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Offset = Vector2.new(0.12, 0.1) }
			)
			v2.Destroying:Connect(function()
				tween:Cancel()
			end)
			tween:Play()
		end

		v2.Color = palette(eventStyleRarity)
	end
}