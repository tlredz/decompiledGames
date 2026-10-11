local ShovelAppearance = {}
local ZeroShovel = require(script.Parent.ZeroShovel)
local AstronomicalShovel = require(script.Parent.AstronomicalShovel)
ShovelAppearance.Colors = {
	Basic = Color3.fromRGB(140, 115, 90),
	Grey = Color3.fromRGB(200, 205, 215),
	Green = Color3.fromRGB(58, 240, 42),
	Blue = Color3.fromRGB(30, 180, 255),
	Purple = Color3.fromRGB(166, 40, 255),
	Golden = Color3.fromRGB(255, 205, 30),
	Red = Color3.fromRGB(255, 40, 45),
	Galaxy = Color3.fromRGB(98, 35, 230),
	Secret = Color3.fromRGB(245, 245, 255),
	Eternal = Color3.fromRGB(245, 40, 225),
	Divine = Color3.fromRGB(255, 230, 25),
	Godly = Color3.fromRGB(162, 241, 255),
	Transcendent = Color3.fromRGB(195, 165, 255),
	Primordial = Color3.fromRGB(12, 12, 17),
	Astronomical = Color3.fromRGB(101, 110, 239),
	Admin = Color3.fromRGB(30, 170, 255)
}

function ShovelAppearance.apply(folder, p)
	if p == "Admin" then
		return
	elseif p == "Primordial" then
		ZeroShovel.apply(folder)
		return
	elseif p == "Astronomical" then
		AstronomicalShovel.apply(folder)
		return
	end

	local v = ShovelAppearance.Colors[p] or ShovelAppearance.Colors.Basic
	local count = 0

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		count += 1

		if part:GetAttribute("OriginalShovelColor") == nil then
			part:SetAttribute("OriginalShovelColor", part.Color)
		end

		local originalShovelColor

		if p == "Basic" then
			originalShovelColor = part:GetAttribute("OriginalShovelColor")
		elseif p == "Divine" then
			originalShovelColor = Color3.fromHSV(count * 0.17 % 1, 0.85, 1)
		elseif p == "Secret" and count % 2 == 0 then
			originalShovelColor = Color3.fromRGB(20, 20, 28)
		else
			originalShovelColor = v
		end

		part.Color = originalShovelColor
	end
end

return ShovelAppearance