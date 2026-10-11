local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnimalVariants = require(ReplicatedStorage.Shared.AnimalVariants)
local v = {
	Green = Color3.fromRGB(134, 255, 125),
	Aqua = Color3.fromRGB(108, 240, 255),
	Red = Color3.fromRGB(255, 122, 122),
	Gold = Color3.fromRGB(255, 216, 92),
	Rainbow = Color3.new(1, 1, 1)
}
local VariantStyle = {}

function VariantStyle.bonus(p)
	if p == "Default" then
		return ""
	end

	return ` ({AnimalVariants.Types[p].Multiplier}×)`
end

function VariantStyle:apply(p)
	if not v[p] then
		return
	end

	self.TextColor3 = v[p]

	if p == "Rainbow" then
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, v.Red),
			ColorSequenceKeypoint.new(0.25, v.Gold),
			ColorSequenceKeypoint.new(0.5, v.Green),
			ColorSequenceKeypoint.new(0.75, v.Aqua),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(231, 153, 255))
		})
		uiGradient.Parent = self
	end
end

return VariantStyle